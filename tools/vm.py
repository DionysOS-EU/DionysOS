#!/usr/bin/env python3
"""DionysOS test VM, driven from the command line.

  vm.py try              open DionysOS in a window, in a VM of its own (login: test, password: test)
                         always the last version that passed the checks; an older VM is kept aside
  vm.py try --usb        the same from the USB stick, with an empty disk, to try the installer
  vm.py try --new        forget the changes of the previous try and take the newest image

  vm.py load             create the disk from the newest image in build/out (test profile)
  vm.py start [--gui]    boot the VM
  vm.py start --usb      boot it on the newest USB stick image; with "load --blank", on an empty disk
  vm.py ssh [COMMAND]    run a command in the VM, or open a shell
  vm.py copy SRC DEST    copy a local file or folder into the VM
  vm.py screenshot FILE  save the VM screen as PNG
  vm.py act ACTION...    use the keyboard and the mouse, as a person would. Actions, in order:
                         click:X,Y  right:X,Y  double:X,Y  move:X,Y  drag:X,Y,X,Y  (pixels of the screenshot)
                         type:TEXT  key:meta_l  key:ctrl-c  wait:SECONDS  shot:FILE
  vm.py film FILE ACTION...  record a video of these actions (start --gpu, with ffmpeg)
  vm.py serve            offer build/updates to the VM, as the update server
  vm.py stop             shut the VM down
  vm.py reset            throw away every change made since load

The VM only ever gets ordinary files as disks. Anything else is refused, and so is running as root.

DIONYSOS_VM_CMDLINE adds kernel options, for example "systemd.show_status=1 loglevel=6".
"""
import argparse
import base64
import functools
import http.server
import json
import os
import shutil
import socket
import subprocess
import sys
import time
from pathlib import Path

import screen

BUILD = Path(__file__).resolve().parent.parent / "build"
CACHE = Path(os.environ.get("DIONYSOS_VM_DIR", Path.home() / ".cache/dionysos-vm"))
KEY, SOCKET, PID, SCREEN = (CACHE / name for name in ("id_ed25519", "qmp.sock", "qemu.pid", "screen.sock"))
BASE, DISK, VARS = (CACHE / name for name in ("base.qcow2", "disk.qcow2", "vars.qcow2"))
OVMF = Path(os.environ.get("OVMF_DIR", "/usr/share/edk2/ovmf"))
SSH_PORT = int(os.environ.get("DIONYSOS_VM_PORT", 2222))
UPDATE_PORT = 8088
SSH_OPTIONS = ["-i", str(KEY), "-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=/dev/null",
               "-o", "LogLevel=ERROR", "-o", "ConnectTimeout=5"]


def run(*command, **options):
    return subprocess.run([str(part) for part in command], check=True, **options)


def ordinary(path):
    """Stop unless this is an ordinary file, or nothing yet. A link to a real disk is refused."""
    real = Path(path).resolve()
    if real.exists() and not real.is_file():
        sys.exit(f"Refused: {path} is not an ordinary file. A test never touches a real disk.")
    return real


def drive(options, path):
    """The QEMU option for a virtual disk, once the files it relies on are checked too."""
    file = ordinary(path)
    if "format=qcow2" in options:
        info = json.loads(run("qemu-img", "info", "--force-share", "--output=json", "-f", "qcow2", file, stdout=subprocess.PIPE).stdout)
        details = info["format-specific"]["data"]
        for other in (info.get("full-backing-filename"), details.get("data-file")):
            if other:
                ordinary(file.parent / other)
    # QEMU reads a single comma as the start of another option.
    return ["-drive", f"{options},file={str(file).replace(',', ',,')}"]


def running():
    try:
        os.kill(int(PID.read_text()), 0)
        return True
    except (FileNotFoundError, ProcessLookupError):
        return False


def smbios():
    """Give the test account our SSH key without writing it into the image."""
    key = base64.b64encode(KEY.with_suffix(".pub").read_bytes()).decode()
    rules = f"d /home/test/.ssh 0700 test test\nf~ /home/test/.ssh/authorized_keys 0600 test test - {key}\n"
    credential = base64.b64encode(rules.encode()).decode()
    strings = f"type=11,value=io.systemd.credential.binary:tmpfiles.extra={credential}"
    if options := os.environ.get("DIONYSOS_VM_CMDLINE"):
        strings += f",value=io.systemd.stub.kernel-cmdline-extra={options}"
    return strings


def qmp(command, **arguments):
    with socket.socket(socket.AF_UNIX) as connection:
        connection.connect(str(SOCKET))
        stream = connection.makefile("rw")
        stream.readline()
        for name, args in (("qmp_capabilities", {}), (command, arguments)):
            stream.write(json.dumps({"execute": name, "arguments": args}) + "\n")
            stream.flush()
            reply = json.loads(stream.readline())
            while "event" in reply:
                reply = json.loads(stream.readline())
            if "error" in reply:
                sys.exit(f"QEMU refused {name}: {reply['error']['desc']}")


def prepare():
    CACHE.mkdir(parents=True, exist_ok=True)
    if not KEY.exists():
        run("ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-C", "dionysos-vm", "-f", KEY)


def newest_image():
    # Leave out the separate partition files, such as dionysos_1.root.raw.
    images = [path for path in (BUILD / "out").glob("dionysos_*.raw")
              if not path.stem.endswith((".root", ".esp"))]
    return max(images, key=lambda path: path.stat().st_mtime, default=None)


def load(args):
    if running():
        sys.exit("The VM is running: stop it first")
    ordinary(BASE)
    if args.blank:
        prepare()
        run("qemu-img", "create", "-q", "-f", "qcow2", BASE, "64G")
        reset(None)
        return
    image = Path(args.image) if args.image else newest_image()
    if not image:
        sys.exit("No image: run build.py VERSION --profile test first")
    prepare()
    run("qemu-img", "convert", "-f", "raw", "-O", "qcow2", ordinary(image), BASE)
    reset(None)


def ready(name):
    """This file of the last version that passed every check, if there is one."""
    checked = BUILD / "ready"
    path = BUILD / "out" / name.format(checked.read_text().strip()) if checked.exists() else None
    return path if path and path.exists() else None


def ready_image():
    return ready("dionysos_{}.raw") or newest_image()


def set_aside(folder):
    """Keep one older VM, because it holds the user's changes."""
    old = folder.with_name(folder.name + "-old")
    shutil.rmtree(old, ignore_errors=True)
    folder.rename(old)
    print(f"Your previous VM is kept in {old}")


def try_(args):
    """Run load and start in another folder, so that tests in progress are not disturbed."""
    kind = "usb" if args.usb else "system"
    folder = Path.home() / ".cache/dionysos-try" / kind
    env = {**os.environ, "DIONYSOS_VM_DIR": str(folder), "DIONYSOS_VM_PORT": "2223" if args.usb else "2224"}
    base = folder / "base.qcow2"
    image = ready_image()
    with socket.socket(socket.AF_UNIX) as control:
        if control.connect_ex(str(folder / "qmp.sock")) == 0:
            sys.exit("DionysOS is already open")
    older = not args.usb and base.exists() and image and base.stat().st_mtime < image.stat().st_mtime
    if older:
        set_aside(folder)
    if args.new or not base.exists():
        run(sys.executable, __file__, "load", *(["--blank"] if args.usb else ["--image", image] if image else []), env=env)
        if args.usb:
            shutil.copy(ordinary(ready("dionysos-usb_{}.img") or newest_stick()), ordinary(folder / "stick.img"))
    run(sys.executable, __file__, "start", "--gui", *(["--usb"] if args.usb else []), env=env)


def newest_stick():
    kept = CACHE / "stick.img"
    if kept.exists():
        return kept
    sticks = sorted((BUILD / "out").glob("dionysos-usb_*.img"), key=lambda path: path.stat().st_mtime)
    if not sticks:
        sys.exit("No USB stick image: run build.py VERSION --profile test first")
    return sticks[-1]


def graphics(args):
    """A window, or --gpu, uses the graphics card of this PC: without it, KWin turns its animations off."""
    # SDL, not GTK: the window of GTK opens at 640x480 and gives that size to the system, which then changes size
    # several times while it starts.
    display = "sdl" if args.gui else "none"
    if args.gui or args.gpu:
        devices = subprocess.run(["qemu-system-x86_64", "-device", "help"], capture_output=True, text=True).stdout
        if "virtio-vga-gl" in devices and Path("/dev/dri/renderD128").exists():
            return ["-device", "virtio-vga-gl", *(["-display", "sdl,gl=on"] if args.gui else
                                                  ["-display", "egl-headless", "-vnc", f"unix:{SCREEN}"])]
        print("No graphics acceleration: animations will be off", file=sys.stderr)
    return ["-vga", "virtio", "-display", display]


def start(args):
    if running():
        sys.exit("The VM is already running")
    if not BASE.exists():
        sys.exit("No disk: run vm.py load first")
    if not DISK.exists():
        run("qemu-img", "create", "-q", "-f", "qcow2", "-b", ordinary(BASE), "-F", "qcow2", ordinary(DISK))
        shutil.copy(OVMF / "OVMF_VARS_4M.qcow2", ordinary(VARS))
    command = ["qemu-system-x86_64", "-machine", "q35,accel=kvm", "-cpu", "host", "-smp", "4", "-m", "6G",
               *drive("if=pflash,format=qcow2,readonly=on", OVMF / "OVMF_CODE_4M.qcow2"),
               *drive("if=pflash,format=qcow2", VARS),
               *drive("if=none,id=disk,format=qcow2,discard=unmap", DISK), "-device", "virtio-blk-pci,drive=disk,bootindex=0",
               "-nic", f"user,model=virtio-net-pci,hostfwd=tcp:127.0.0.1:{SSH_PORT}-:22",
               "-device", "virtio-rng-pci", *graphics(args), "-device", "qemu-xhci", "-device", "usb-tablet",
               "-qmp", f"unix:{SOCKET},server,nowait", "-pidfile", str(PID), "-smbios", smbios(),
               "-serial", f"file:{CACHE / 'serial.log'}"]
    if args.usb:
        # After the disk: an empty disk starts the stick, and the restart that ends the installation starts the disk.
        command += [*drive("if=none,id=stick,format=raw,snapshot=on", newest_stick()), "-device", "usb-storage,drive=stick,removable=on,bootindex=1"]
    # Left by a VM with the graphics card: it would hide that this one has none.
    SCREEN.unlink(missing_ok=True)
    subprocess.Popen(command, start_new_session=True,
                     stdout=(CACHE / "qemu.log").open("w"), stderr=subprocess.STDOUT)
    for _ in range(60):
        if subprocess.run(["ssh", *SSH_OPTIONS, "-p", str(SSH_PORT), "test@127.0.0.1", "true"],
                          stderr=subprocess.DEVNULL).returncode == 0:
            print("Ready")
            return
        time.sleep(2)
    sys.exit(f"No SSH answer after two minutes: see {CACHE / 'qemu.log'} and vm.py screenshot")


def ssh(args):
    sys.exit(subprocess.run(["ssh", *SSH_OPTIONS, "-p", str(SSH_PORT), "test@127.0.0.1",
                             *args.command]).returncode)


def copy(args):
    run("scp", "-r", *SSH_OPTIONS, "-P", SSH_PORT, args.source, f"test@127.0.0.1:{args.destination}")


def capture(file):
    if SCREEN.exists():
        screen.shot(SCREEN, file)
    else:
        qmp("screendump", filename=str(Path(file).resolve()), format="png")


def screenshot(args):
    capture(args.file)


def film(args):
    screen.film(SCREEN, args.file, lambda: act(args))


# Keys of the French keyboard of the test account, by their American names.
KEYS = {**dict(zip("abcdefghijklmnopqrstuvwxyz", "qbcdefghijkl;noparstuvzxyw")), " ": "spc", "\n": "ret",
        "&": "1", "é": "2", '"': "3", "'": "4", "(": "5", "-": "6", "è": "7", "_": "8", "ç": "9", "à": "0", ")": "minus",
        "=": "equal", ",": "m", ";": "comma", ":": "dot", "!": "slash", "ù": "apostrophe", "$": "bracket_right"}
SHIFTED = {**dict(zip("1234567890", "1234567890")), "?": "m", ".": "comma", "/": "dot", "+": "equal"}


def press(*keys):
    names = [{"type": "qcode", "data": "semicolon" if key == ";" else key} for key in keys]
    qmp("send-key", keys=names)
    time.sleep(0.08)


def write(text):
    for letter in text:
        if letter in KEYS:
            press(KEYS[letter])
        elif letter.lower() in KEYS and letter.isupper():
            press("shift", KEYS[letter.lower()])
        elif letter in SHIFTED:
            press("shift", SHIFTED[letter])
        else:
            sys.exit(f"No key for {letter!r}")


def screen_size():
    if SCREEN.exists():
        shown = screen.Screen(SCREEN)
        return shown.width, shown.height
    size = CACHE / "size.ppm"
    qmp("screendump", filename=str(size))
    return map(int, size.open("rb").read(40).split()[1:3])


def mouse(kind, *point):
    width, height = screen_size()

    def move(x, y):
        qmp("input-send-event", events=[
            {"type": "abs", "data": {"axis": axis, "value": round(float(value) * 32767 / length)}}
            for axis, value, length in (("x", x, width), ("y", y, height))])
        time.sleep(0.08)

    def button(down, name="right" if kind == "right" else "left"):
        qmp("input-send-event", events=[{"type": "btn", "data": {"button": name, "down": down}}])
        time.sleep(0.06)

    move(*point[:2])
    if kind == "drag":
        button(True)
        for step in range(1, 11):
            move(*(float(a) + (float(b) - float(a)) * step / 10 for a, b in zip(point[:2], point[2:])))
        button(False)
    for _ in range({"click": 1, "right": 1, "double": 2}.get(kind, 0)):
        button(True)
        button(False)


def act(args):
    for action in args.actions:
        kind, _, value = action.partition(":")
        if kind == "type":
            write(value)
        elif kind == "key":
            press(*value.split("-"))
        elif kind == "wait":
            time.sleep(float(value))
        elif kind == "shot":
            capture(value)
        elif kind in ("click", "right", "double", "move", "drag"):
            mouse(kind, *value.split(","))
        else:
            sys.exit(f"Unknown action: {action}")


def serve(_):
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=BUILD / "updates")
    http.server.ThreadingHTTPServer(("127.0.0.1", UPDATE_PORT), handler).serve_forever()


def stop(_):
    if not running():
        return
    # The power button would only open a question on the desktop.
    subprocess.run(["ssh", *SSH_OPTIONS, "-p", str(SSH_PORT), "test@127.0.0.1", "sudo systemctl poweroff"])
    for _ in range(45):
        if not running():
            return
        time.sleep(1)
    print("No clean shutdown after 45 seconds: powering off")
    qmp("quit")


def reset(_):
    if running():
        sys.exit("The VM is running: stop it first")
    DISK.unlink(missing_ok=True)
    VARS.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    actions = parser.add_subparsers(required=True)
    for action in (try_, load, start, ssh, copy, screenshot, act, film, serve, stop, reset):
        command = actions.add_parser(action.__name__.strip("_"))
        command.set_defaults(action=action)
        if action is start:
            command.add_argument("--gui", action="store_true")
            command.add_argument("--gpu", action="store_true")
            command.add_argument("--usb", action="store_true")
        elif action is try_:
            command.add_argument("--usb", action="store_true")
            command.add_argument("--new", action="store_true")
        elif action is load:
            command.add_argument("--blank", action="store_true")
            command.add_argument("--image")
        elif action in (act, film):
            if action is film:
                command.add_argument("file")
            command.add_argument("actions", nargs="+")
        elif action is ssh:
            command.add_argument("command", nargs=argparse.REMAINDER)
        elif action is copy:
            command.add_argument("source")
            command.add_argument("destination")
        elif action is screenshot:
            command.add_argument("file")
    args = parser.parse_args()
    if os.geteuid() == 0:
        sys.exit("Do not run this as root: an ordinary account cannot open the disks of this PC")
    args.action(args)


if __name__ == "__main__":
    main()
