"""Resolve timed text for the track selected in the Plasma MPRIS model."""
import http.client
import json
import os
import re
import stat
import sys
from pathlib import Path
from urllib.parse import unquote, urlencode, urlsplit

import dbus

LIMIT = 256 * 1024


def read_lrc(path):
    try:
        if not path.is_relative_to(Path.home()) or path.is_symlink():
            return ""
        resolved = path.resolve(strict=True)
        if not resolved.is_relative_to(Path.home()) or not resolved.is_file():
            return ""
        fd = os.open(resolved, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        with os.fdopen(fd, "rb") as stream:
            info = os.fstat(stream.fileno())
            if not stat.S_ISREG(info.st_mode) or info.st_uid != os.getuid() or info.st_size > LIMIT:
                return ""
            text = stream.read(LIMIT + 1).decode("utf-8-sig")
            return text if re.search(r"\[\d+:\d+", text) else ""
    except (ValueError, OSError, RuntimeError):
        return ""


def local(identity, title, artist, album, duration):
    bus = dbus.SessionBus()
    names = [n for n in bus.list_names() if n.startswith("org.mpris.MediaPlayer2.")][:16]
    for name in names:
        try:
            obj = bus.get_object(name, "/org/mpris/MediaPlayer2", introspect=False)
            props = dbus.Interface(obj, "org.freedesktop.DBus.Properties")
            if props.Get("org.mpris.MediaPlayer2", "Identity", timeout=.4) != identity:
                continue
            meta = props.Get("org.mpris.MediaPlayer2.Player", "Metadata", timeout=.4)
            if meta.get("xesam:title") != title or (album and meta.get("xesam:album") and album != meta["xesam:album"]):
                continue
            artists = meta.get("xesam:artist", [])
            if artist and artists and not any(str(a) in artist for a in artists):
                continue
            url = urlsplit(str(meta.get("xesam:url", "")))
            if url.scheme == "file" and url.netloc in ("","localhost"):
                path = Path(unquote(url.path))
                if path.is_absolute() and path.name:
                    text = read_lrc(path.with_suffix(".lrc"))
                    if text:
                        return text
            for tag in ("xesam:asText", "xesam:lyrics", "lyrics"):
                value = meta.get(tag)
                if isinstance(value, str) and 0 < len(value) <= LIMIT:
                    return str(value)
        except (dbus.DBusException, ValueError, OSError):
            continue
    return ""


def normalize(value):
    if not isinstance(value, str):
        return ""
    return " ".join(re.findall(r"\w+", value.casefold()))


def match(records, title, artist, album, duration):
    candidates = []
    for row in records if isinstance(records, list) else []:
        if not isinstance(row, dict) or normalize(row.get("trackName")) != normalize(title):
            continue
        if normalize(row.get("artistName")) != normalize(artist):
            continue
        length = row.get("duration")
        if not isinstance(length, (float, int)) or not 0 <= abs(length - duration) <= 3:
            continue
        synced = row.get("syncedLyrics")
        plain = row.get("plainLyrics")
        timed = isinstance(synced, str) and bool(re.search(r"\[\d+:\d+", synced))
        text = synced if timed else plain
        if isinstance(text, str) and 0 < len(text.strip()) <= LIMIT:
            item = {"state": "found", "text": text}
        elif row.get("instrumental") is True:
            item = {"state": "instrumental"}
        else:
            continue
        score = (not timed, normalize(row.get("albumName")) != normalize(album), abs(length-duration))
        candidates.append((score, item))
    return min(candidates, key=lambda candidate: candidate[0])[1] if candidates else {"state":"missing"}


def online(title, artist, album, duration):
    if not artist.strip() or not 1 <= duration <= 3600 or max(len(title),len(artist)) > 300:
        return {"state": "missing"}
    connection = http.client.HTTPSConnection("lrclib.net", timeout=5)
    try:
        query = urlencode({"track_name": title, "artist_name": artist})
        connection.request("GET", "/api/search?" + query, headers={
            "User-Agent": "OrlaPlasma/4.1 (KDE Plasma media widget)", "Accept":"application/json"
        })
        response = connection.getresponse()
        if response.status == 404:
            return {"state": "missing"}
        if response.status != 200:
            return {"state": "error"}
        payload = response.read(2*1024*1024+1)
        if len(payload)>2*1024*1024:
            return {"state": "error"}
        return match(json.loads(payload),title,artist,album,duration)
    except (OSError, ValueError, http.client.HTTPException):
        return {"state": "error"}
    finally:
        connection.close()


def lookup(track):
    identity, title, artist, album, duration = track
    if not title:
        return {"state": "empty"}
    try:
        text = local(*track)
    except dbus.DBusException:
        text = ""
    if text:
        return {"state": "found", "text": text}
    return online(title, artist, album, duration)


if __name__ == "__main__":
    track = json.loads(unquote(sys.argv[1]))
    print(json.dumps(lookup(track), ensure_ascii=True))
