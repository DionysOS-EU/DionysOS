#!/bin/sh
# usb.sh VERSION: called by build.py inside the build container, in build/usb.
set -eu
start=../out/dionysos_$1.efi

mkdir -p start/EFI/BOOT start/EFI/Linux start/loader start/dionysos
cp /usr/lib/systemd/boot/efi/systemd-bootx64.efi start/EFI/BOOT/BOOTX64.EFI
printf 'timeout 0\n' > start/loader/loader.conf
# The ordinary start file, for the installer to copy.
cp "$start" start/dionysos/

# The same kernel and first stage, with another command line.
python3 - "$start" <<'PYTHON'
import sys
import pefile
for section in pefile.PE(sys.argv[1], fast_load=True).sections:
    name = section.Name.rstrip(b"\0").decode()
    if name in (".linux", ".initrd", ".osrel", ".uname", ".cmdline", ".splash", ".ucode"):
        with open("section" + name, "wb") as out:
            out.write(section.get_data()[:section.Misc_VirtualSize])
PYTHON
cmdline=$(sed "s/root=PARTLABEL=dionysos_$1/root=PARTLABEL=dionysos-live_$1 dionysos.live/" section.cmdline)
case "$cmdline" in *dionysos.live*) ;; *) echo "Unexpected command line: $cmdline" >&2; exit 1 ;; esac
[ ! -e section.ucode ] || microcode=--microcode=section.ucode
ukify build --linux=section.linux --initrd=section.initrd --os-release=@section.osrel --uname="$(cat section.uname)" \
    ${microcode:-} --splash=section.splash --cmdline="$cmdline" --stub=/usr/lib/systemd/boot/efi/linuxx64.efi.stub \
    --output="start/EFI/Linux/dionysos-live_$1.efi" >/dev/null

# Leave out the empty end of the slot.
size=$(dump.erofs -s "../out/dionysos_$1.root.raw" | awk '
    /Filesystem blocks/ { blocks = $NF } /blocksize/ { block = $NF } END { print blocks * (block ? block : 4096) }')
[ "$size" -gt 1000000000 ] || { echo "Unexpected system size: $size" >&2; exit 1; }
head -c "$size" "../out/dionysos_$1.root.raw" > system.raw

rm -f "../out/dionysos-usb_$1.img"
systemd-repart --offline=yes --empty=create --size=auto --definitions=repart.d --dry-run=no --pretty=no "../out/dionysos-usb_$1.img"
