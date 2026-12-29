import json
import os
import signal
import sys
import time
from pathlib import Path


PROC = Path("/proc")
PAGE_MIB = os.sysconf("SC_PAGE_SIZE") / (1024 * 1024)
PROTECTED = (
    "systemd", "plasmashell", "plasma-session", "plasma_session",
    "startplasma", "kwin", "ksmserver", "kded", "kglobalaccel",
    "kscreenlocker", "dbus-", "pipewire", "wireplumber", "polkit",
    "xdg-desktop-portal", "xwayland", "xorg", "sddm", "powerdevil",
)


def read_process(pid):
    entry = PROC / str(pid)
    head, _, tail = (entry / "stat").read_text(errors="replace").rpartition(")")
    fields = tail.split()
    if len(fields) < 22:
        raise ValueError("Incomplete process stat")
    name = head.partition("(")[2]
    return {
        "pid": pid,
        "name": name or str(pid),
        "state": fields[0],
        "parent": int(fields[1]),
        "ticks": int(fields[11]) + int(fields[12]),
        "start": fields[19],
        "mib": round(max(0, int(fields[21])) * PAGE_MIB, 1),
    }


def process_ancestors():
    ancestors = {os.getpid()}
    pid = os.getppid()
    while pid > 1 and pid not in ancestors:
        ancestors.add(pid)
        try:
            pid = read_process(pid)["parent"]
        except (OSError, ValueError):
            break
    return ancestors


def can_end(process, ancestors):
    pid = process["pid"]
    uid = os.getuid()
    if uid == 0 or pid <= 1 or pid in ancestors or process["state"] in ("Z", "X"):
        return False
    if process["name"].lower().startswith(PROTECTED):
        return False
    directory = PROC / str(pid)
    try:
        if directory.stat().st_uid != uid:
            return False
        exe = os.readlink(directory / "exe").rsplit("/", 1)[-1]
        return not exe.lower().startswith(PROTECTED)
    except OSError:
        return False


def cpu_ticks():
    with (PROC / "stat").open() as stats:
        # The guest counters are already included in user and nice.
        return sum(int(value) for value in stats.readline().split()[1:9])


def snapshot():
    rows = []
    for directory in PROC.iterdir():
        if not directory.name.isdecimal():
            continue
        try:
            rows.append(read_process(int(directory.name)))
        except (OSError, ValueError):
            # Processes can exit between enumeration and reading stat.
            continue
    return rows


def collect():
    total_before = cpu_ticks()
    previous = {(row["pid"], row["start"]): row["ticks"] for row in snapshot()}
    time.sleep(0.24)
    rows = snapshot()
    elapsed = max(1, cpu_ticks() - total_before)
    ancestors = process_ancestors()
    result = []
    for row in rows:
        ticks = row.pop("ticks")
        delta = ticks - previous.get((row["pid"], row["start"]), ticks)
        row["cpu"] = round(max(0.0, min(100.0, delta * 100 / elapsed)), 1)
        row["allowed"] = can_end(row, ancestors)
        del row["parent"], row["state"]
        result.append(row)
    result.sort(key=lambda row: (-row["cpu"], -row["mib"], row["pid"]))
    return {"rows": result}


def terminate(pid_arg, start):
    if not (pid_arg.isascii() and pid_arg.isdecimal() and len(pid_arg) <= 10
            and start.isascii() and start.isdecimal() and len(start) <= 20):
        return {"ok": False, "message": "Identificação do processo inválida."}
    pid = int(pid_arg)
    if not 1 < pid <= 2147483647:
        return {"ok": False, "message": "Identificação do processo inválida."}
    if not hasattr(os, "pidfd_open") or not hasattr(signal, "pidfd_send_signal"):
        return {"ok": False, "message": "O sistema não oferece encerramento seguro por PID."}
    try:
        descriptor = os.pidfd_open(pid)
        try:
            process = read_process(pid)
            if process["start"] != start:
                return {"ok": False, "message": "O processo já mudou. Atualize a lista."}
            if not can_end(process, process_ancestors()):
                return {"ok": False, "message": "O processo pertence a outra conta ou está protegido."}
            signal.pidfd_send_signal(descriptor, signal.SIGTERM)
        finally:
            os.close(descriptor)
    except (FileNotFoundError, ProcessLookupError):
        return {"ok": False, "message": "O processo já saiu."}
    except (OSError, ValueError):
        return {"ok": False, "message": "Não foi possível solicitar o encerramento."}
    return {"ok": True, "message": "Encerramento solicitado."}


if __name__ == "__main__":
    if len(sys.argv) == 1:
        try:
            result = collect()
        except (OSError, ValueError):
            result = {"rows": [], "message": "Não foi possível ler os processos."}
    elif len(sys.argv) == 3:
        result = terminate(sys.argv[1], sys.argv[2])
    else:
        result = {"ok": False, "message": "Identificação do processo inválida."}
    print(json.dumps(result, ensure_ascii=True))
