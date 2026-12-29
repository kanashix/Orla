import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "br.local.orla.music/contents/ui"))
import lyrics


class LyricsTests(unittest.TestCase):
    track = ("Player", "Teste - Ao Vivo", "Orla", "Demo", 120)
    row = dict(trackName="Teste (Ao Vivo)", artistName="Orla", duration=121,
               plainLyrics="Teste", albumName="Demo")

    def choose(self, *rows):
        return lyrics.match(list(rows), *self.track[1:])

    def test_local_first(self):
        with patch.object(lyrics, "local", return_value="[00:02]Teste"), patch.object(lyrics, "online") as net:
            self.assertEqual(lyrics.lookup(self.track)["text"], "[00:02]Teste")
            net.assert_not_called()

    def test_timed_preferred(self):
        timed = dict(self.row, syncedLyrics="[00:01]Teste")
        self.assertEqual(self.choose(self.row, timed)["text"], timed["syncedLyrics"])

    def test_reject_other_recordings(self):
        for key, value in [("duration", 124), ("artistName", "Outro"), ("trackName", "Teste")]:
            self.assertEqual(self.choose(dict(self.row, **{key:value}))["state"], "missing")

    def test_plain_and_instrumental(self):
        self.assertEqual(self.choose(self.row)["text"], "Teste")
        self.assertEqual(self.choose(dict(self.row, plainLyrics=None, instrumental=True))["state"], "instrumental")

    def test_network_timeout(self):
        with patch.object(lyrics.http.client, "HTTPSConnection") as conn:
            conn.return_value.request.side_effect = TimeoutError()
            self.assertEqual(lyrics.online(*self.track[1:])["state"], "error")
            conn.return_value.close.assert_called_once()
