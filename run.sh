#!/bin/sh
# Open DionysOS in a QEMU window. Login: test, password: test
#
#   ./run.sh              start it (always the last checked version; an older VM is kept aside)
#   ./run.sh new          start again from the newest image
#   ./run.sh installer    start from the USB stick, with an empty disk to install on
#
# Your own disks are safe: DionysOS only sees files kept in ~/.cache/dionysos-try, even when it erases "the whole disk".
set -eu
cd "$(dirname "$0")"

command -v qemu-system-x86_64 >/dev/null || { echo "QEMU is missing. On Fedora: sudo dnf install qemu-kvm"; exit 1; }
if [ ! -e "$HOME/.cache/dionysos-try" ] && ! ls build/out/dionysos_*.raw >/dev/null 2>&1; then
    echo "No image yet. Build one first: tools/build.py 1 --profile test"
    exit 1
fi

case "${1:-}" in
    "") exec tools/vm.py try ;;
    new) exec tools/vm.py try --new ;;
    installer) exec tools/vm.py try --usb --new ;;
    *) sed -n '2,8s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
