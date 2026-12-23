#!/usr/bin/python3 -I
"""Данные и действия панели Super+M (services/ControlService.qml): то, чего нет у сервисов оболочки. Вывод — JSON.

  control.py dns                     DNS активного подключения: {"uuid", "dev", "servers": [...]}
  control.py dns-set UUID DEV [IP…]  свои адреса (без адресов — от роутера); применяется без переподключения
  control.py vpn                     Tailscale (запущен ли, выходные узлы) и v2rayN (туннель, имя профиля)
  control.py tailscale up|down
  control.py exit [IP]               выходной узел Tailscale (без IP — без него)
  control.py themes                  темы райса с цветами из их caelestia.json и пара «светлая ↔ тёмная»
  control.py power                   кто управляет питанием и какой сейчас режим

Сеть не трогает: имя профиля v2rayN берётся из его базы, адреса серверов не выводятся.
"""
import glob
import json
import os
import sqlite3
import subprocess
import sys

HOME = os.path.expanduser("~")


def run(*cmd, timeout=6):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    except (OSError, subprocess.SubprocessError):
        return subprocess.CompletedProcess(cmd, 1, "", "")


def dns():
    """Подключение — Wi-Fi, иначе кабель: маршрут по умолчанию под VPN указывал бы на туннель."""
    best = None
    for line in run("nmcli", "-t", "-f", "UUID,TYPE,DEVICE", "con", "show", "--active").stdout.splitlines():
        uuid, kind, dev = (line.split(":") + ["", ""])[:3]
        rank = {"802-11-wireless": 0, "802-3-ethernet": 1}.get(kind)
        if rank is not None and (best is None or rank < best[0]):
            best = (rank, uuid, dev)
    if not best:
        return {"uuid": "", "dev": "", "servers": []}
    out = run("nmcli", "-g", "ipv4.dns,ipv6.dns", "con", "show", "uuid", best[1]).stdout.replace("\\:", ":")
    servers = [x.strip() for x in out.replace("\n", ",").split(",") if x.strip()]
    return {"uuid": best[1], "dev": best[2], "servers": servers}


def dns_set(uuid, dev, servers):
    v4 = ",".join(s for s in servers if ":" not in s)
    v6 = ",".join(s for s in servers if ":" in s)
    own = "yes" if servers else "no"
    r = run("nmcli", "con", "mod", "uuid", uuid, "ipv4.dns", v4, "ipv4.ignore-auto-dns", own,
            "ipv6.dns", v6, "ipv6.ignore-auto-dns", own)
    if r.returncode == 0 and dev:
        r = run("nmcli", "dev", "reapply", dev, timeout=15)
    return {"ok": r.returncode == 0}


def tailscale():
    r = run("tailscale", "status", "--json")
    try:
        s = json.loads(r.stdout)
    except ValueError:
        return {"present": False, "up": False, "login": False, "exit": "", "nodes": []}
    nodes, current = [], ""
    for p in (s.get("Peer") or {}).values():
        if not p.get("ExitNodeOption"):
            continue
        ip = (p.get("TailscaleIPs") or [""])[0]
        loc = p.get("Location") or {}
        nodes.append({"ip": ip, "name": p.get("HostName", ""), "online": bool(p.get("Online")),
                      "place": ", ".join(x for x in (loc.get("City"), loc.get("Country")) if x)})
        if p.get("ExitNode"):
            current = ip
    nodes.sort(key=lambda n: (n["ip"] != current, not n["online"], n["name"]))
    return {"present": True, "up": s.get("BackendState") == "Running", "login": s.get("BackendState") == "NeedsLogin",
            "exit": current, "nodes": nodes[:8]}


def v2rayn():
    out = {"present": False, "up": any("tun" in n for n in os.listdir("/sys/class/net") if n != "tailscale0"), "name": ""}
    base = os.path.join(HOME, ".local/share/v2rayN/guiConfigs")
    try:
        idx = json.load(open(os.path.join(base, "guiNConfig.json"))).get("IndexId")
        db = sqlite3.connect(f"file:{os.path.join(base, 'guiNDB.db')}?mode=ro", uri=True, timeout=1)
        row = db.execute("select Remarks from ProfileItem where IndexId=?", (idx,)).fetchone()
        db.close()
    except (OSError, ValueError, sqlite3.Error):
        return out
    out.update(present=True, name=(row[0] if row else "") or "")
    return out


# пары, которые не выводятся из имени
PAIRS = {"catppuccin-latte": "catppuccin-mocha", "catppuccin-frappe": "catppuccin-latte",
         "catppuccin-macchiato": "catppuccin-latte", "catppuccin-mocha": "catppuccin-latte",
         "rosepine-dawn": "rosepine-main", "rosepine-main": "rosepine-dawn", "rosepine-moon": "rosepine-dawn",
         "dark": "light", "light": "dark"}


def themes():
    out = {}
    for path in sorted(glob.glob(os.path.join(HOME, ".config/omarchy/themes/caelestia-*/caelestia.json"))):
        tid = os.path.basename(os.path.dirname(path))
        try:
            s = json.load(open(path))
            r = s["roles"]
            out[tid] = {"id": tid, "mode": s["mode"], "bg": r["surfaceContainerHighest"], "a": r["primary"],
                        "b": r["secondary"], "c": r["tertiary"], "pair": "",
                        "name": tid[len("caelestia-"):].replace("-", " ").title()}
        except (OSError, ValueError, KeyError):
            continue
    for tid, t in out.items():
        name = tid[len("caelestia-"):]
        other = PAIRS.get(name)
        if not other and name.endswith("-dark"):
            other = name[:-5] + "-light"
        elif not other and name.endswith("-light"):
            other = name[:-6] + "-dark"
        pair = "caelestia-" + (other or "")
        t["pair"] = pair if pair in out else ""
    return sorted(out.values(), key=lambda t: (t["mode"] != "dark", t["id"]))


def power():
    active = run("systemctl", "is-active", "power-profiles-daemon", "tlp-pd", "tuned-ppd", "tlp").stdout.split()
    active += [""] * (4 - len(active))
    try:
        mode = open("/sys/firmware/acpi/platform_profile").read().strip()
    except OSError:
        mode = ""
    return {"profiles": "active" in active[:3], "tlp": active[3] == "active", "mode": mode}


def main(a):
    if a[:1] == ["dns"]:
        return dns()
    if a[:1] == ["dns-set"] and len(a) >= 3:
        return dns_set(a[1], a[2], a[3:])
    if a[:1] == ["vpn"]:
        return {"tailscale": tailscale(), "v2rayn": v2rayn()}
    if a in (["tailscale", "up"], ["tailscale", "down"]):
        extra = ["--timeout", "12s"] if a[1] == "up" else []
        return {"ok": run("tailscale", a[1], *extra, timeout=20).returncode == 0}
    if a[:1] == ["exit"] and len(a) <= 2:
        return {"ok": run("tailscale", "set", "--exit-node=" + (a[1] if len(a) > 1 else "")).returncode == 0}
    if a == ["themes"]:
        return themes()
    if a == ["power"]:
        return power()
    sys.exit(__doc__)


if __name__ == "__main__":
    print(json.dumps(main(sys.argv[1:]), ensure_ascii=False))
