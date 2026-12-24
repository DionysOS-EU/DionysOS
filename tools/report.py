#!/usr/bin/env python3
"""Judge the version that runs in the test VM, and write docs/reports/VERSION.md.

  report.py            run every check of CHECKS in the VM started by vm.py
  report.py --seen     add what was looked at by hand: build/seen/VERSION.json, a list of [part, check, "pass"|"fail"|"untested", note]

A check that cannot run fails: nothing is counted as passed without a proof from the VM.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODULE = "/usr/lib/x86_64-linux-gnu/qt6/qml/DionysOS"

# Part, what must be true, command in the VM, regular expression that its output must match. With a group, the group is shown.
CHECKS = [
    ("Start", "No failed service, system or session", "systemctl --failed --no-legend; systemctl --user --failed --no-legend; echo end", r"\Aend\Z"),
    ("Start", "Ready to sign in in less than 15 s", "systemd-analyze", r"= (\d\.\d+s|1[0-4]\.\d+s)"),
    ("Start", "The version is confirmed after a good start", "sudo ls /boot/EFI/Linux", r"\A(?:dionysos_\d+\.efi\n?)+\Z"),
    ("Robustness", "The system cannot be written, even by an administrator", "sudo touch /usr/x 2>&1; findmnt -no OPTIONS /", r"Read-only[^\n]*\nro,"),
    ("Robustness", "Its content is verified at each read", "sudo dmsetup status", r"verity"),
    ("Robustness", "Two places for the system on the disk", "lsblk -no PARTLABEL | grep -cE '^dionysos_[0-9]+$|^_empty$'", r"^([2-9])"),
    ("Robustness", "Files, settings, and apps are apart from the system", "for f in / /home /var/lib/flatpak; do findmnt -no SOURCE --target $f | cut -d[ -f1; done", r"\A(/\S+)\n(?!\1$)(/\S+)\n\2\Z"),
    ("Security", "Updates must be signed", "grep -Lx Verify=yes /usr/lib/sysupdate.d/*.transfer; ls /usr/lib/sysupdate.d /usr/lib/systemd/import-pubring.gpg", r"\A/usr/lib/systemd/import-pubring.gpg\n"),
    ("Security", "No service listens to the network, apart from the test access", "sudo ss -Htulnp | grep -v '127\\.\\|\\[::1\\]\\|:22 \\|%lo' | grep -v 'fe80\\|:546\\|:68 '; echo end", r"\Aend\Z"),
    ("Security", "AppArmor protects the system: profiles in place", "sudo aa-status --enabled && sudo aa-status --json | python3 -c 'import json,sys; print(len(json.load(sys.stdin)[\"profiles\"]))'", r"(\d{2,})"),
    ("Security", "The administrator account has no password to guess", "sudo passwd -S root", r"root (L|NP|LK)"),
    ("Security", "Apps of the store are isolated", "flatpak remotes --system --columns=name,options", r"flathub"),
    ("Privacy", "No program that reports to its maker", "ls /usr/bin /usr/libexec /usr/lib/systemd/system | grep -iE 'popularity-contest|apport|whoopsie|telemetry|kuserfeedback'; echo end", r"\Aend\Z"),
    ("Privacy", "Feedback of KDE is off", "grep -rhoi 'FeedbackLevel=.*' /etc/xdg/PlasmaUserFeedback /usr/share/dionysos/xdg/PlasmaUserFeedback ~/.config/PlasmaUserFeedback 2>/dev/null; echo end", r"\A(FeedbackLevel=0\s+)*end\Z"),
    ("Privacy", "Firefox: telemetry off, tracker blocker on", "cat /etc/firefox/policies/policies.json", r'(?s)(?=.*"DisableTelemetry": true)(?=.*uBlock)'),
    ("Desktop", "Every app of the menu has a program and an icon", """python3 - <<'P'
import configparser, glob, shutil
missing = []
for path in glob.glob('/usr/share/applications/*.desktop') + glob.glob('/usr/local/share/applications/*.desktop'):
    entry = configparser.RawConfigParser(strict=False); entry.optionxform = str; entry.read(path)
    app = entry['Desktop Entry']
    if app.get('NoDisplay') == 'true' or app.get('Hidden') == 'true' or app.get('Type') != 'Application':
        continue
    icon = app.get('Icon', '')
    if not shutil.which(app.get('Exec', '').split()[0].strip('"')) or not (glob.glob(f'/usr/share/icons/*/**/{icon}.*', recursive=True) or glob.glob(f'/usr/share/pixmaps/{icon}.*')):
        missing.append(path)
print(missing)
P""", r"^\[\]$"),
    ("Desktop", "32 countries: picture and name", f"""python3 - <<'P'
import json, os, re
share = '/usr/share/dionysos/'
pictures = [p for p in json.load(open(share + 'pictures/pictures.json')) if 'country' in p]
texts = open('{MODULE}/looks.js').read()
print(sum(os.path.exists(share + 'pictures/' + p['file']) and os.path.exists(share + 'pictures/' + p['thumb'])
          and len(re.findall(r'\\b' + p['country'] + ': "|' + p['country'] + r':\\s+"', texts)) == 2 for p in pictures))
P""", r"^(32)$"),
    ("Desktop", "Files shows \"This PC\" first", "grep -m 1 -o 'bookmark href=.*' ~/.local/share/user-places.xbel", r"/dionysos/this-pc\""),
    ("Desktop", "Our windows open without an error", "for w in appearance welcome repair athena pythia; do QT_QPA_PLATFORM=offscreen QML_XHR_ALLOW_FILE_READ=1 QML_XHR_ALLOW_FILE_WRITE=1 timeout 4 qml6 /usr/share/dionysos/$w/Main.qml 2>&1 | grep -E 'Error|is not|Cannot|Unable|unavailable' | head -2; done; echo end", r"\Aend\Z"),
    ("Desktop", "No error of ours in the session", "journalctl --user -b -q --no-pager | grep -E '(DionysOS|org\\.dionysos|/dionysos/).*(Error|is not|Cannot|undefined)' | head -3; echo end", r"\Aend\Z"),
    ("Lightness", "Memory in use on the desktop, under 1,400 MB", "free -m | awk '/^Mem/ {print $3 \" MB\"}'", r"^([1-9]\d{2} MB|1[0-3]\d{2} MB)$"),
    ("Lightness", "The system takes less than 3 GB", "df -BMB --output=used / | tail -1", r"^\s*([12]?\d{3}MB)$"),
    ("Lightness", "At rest, the processor is under 3 %", "top -bn2 -d 10 | grep '^%Cpu' | tail -1 | sed 's/,/./g' | grep -oE '[0-9.]+ id'", r"^\.?(9[7-9]\.\d|100\.0) id"),
]


def in_vm(command):
    session = ("export LC_ALL=C.UTF-8 XDG_RUNTIME_DIR=/run/user/$(id -u) DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u)/bus; "
               "export $(systemctl --user show-environment | grep -E '^(WAYLAND_DISPLAY|XDG_CONFIG_DIRS|XDG_CURRENT_DESKTOP)=')\n")
    try:
        done = subprocess.run([sys.executable, ROOT / "tools/vm.py", "ssh", "bash", "-s"], input=session + command + "\n", capture_output=True, text=True, timeout=90)
    except subprocess.TimeoutExpired:
        return "no answer in 90 s"
    return done.stdout.strip()


def judge(output, expected):
    """The result, and what to show for it: the measure, or what was wrong."""
    found = re.search(expected, output)
    if found:
        return "pass", next((group for group in found.groups() if group), "")
    return "fail", " ".join(output.split())[:160].replace("|", "/") or "no output"


def write(version, rows):
    parts = list(dict.fromkeys(row[0] for row in rows))
    count = {result: sum(row[2] == result for row in rows) for result in ("pass", "fail", "untested")}
    lines = [f"# Version {version}", "",
             f"**{count['pass']} of {count['pass'] + count['fail']} checks passed**, {count['untested']} not done. "
             "In a virtual machine, never on a real PC. Written by `tools/report.py`; the rows marked \"seen\" were checked on screenshots.", "",
             "| | Passed | Failed | Not done |", "| --- | ---: | ---: | ---: |"]
    lines += [f"| {part} | " + " | ".join(str(sum(row[0] == part and row[2] == result for row in rows)) for result in count) + " |" for part in parts]
    failed = [row for row in rows if row[2] == "fail"]
    if failed:
        lines += ["", "## To repair", ""] + [f"- {check}: {note}" for _, check, _, note in failed]
    for part in parts:
        lines += ["", f"## {part}", "", "| Check | Result | Detail |", "| --- | --- | --- |"]
        lines += [f"| {check} | {result.capitalize()} | {note} |" for owner, check, result, note in rows if owner == part]
    path = ROOT / f"docs/reports/{version}.md"
    path.parent.mkdir(exist_ok=True)
    path.write_text("\n".join(lines) + "\n")
    return path, count


def main():
    version = in_vm(". /usr/lib/os-release; echo $IMAGE_VERSION")
    if not version.isdigit():
        sys.exit("The test VM does not answer: run vm.py start first")
    rows = [(part, check, *judge(in_vm(command), expected)) for part, check, command, expected in CHECKS]
    if "--seen" in sys.argv:
        seen = json.loads((ROOT / f"build/seen/{version}.json").read_text())
        rows += [(part, check, result, note if result == "untested" else f"Seen. {note}".strip()) for part, check, result, note in seen]
    path, count = write(version, rows)
    print(path, count)
    for part, check, result, note in rows:
        if result != "pass":
            print(f"{result.upper()} {part}: {check}: {note}")


if __name__ == "__main__":
    main()
