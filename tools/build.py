#!/usr/bin/env python3
"""Build a DionysOS image on Debian: build.py VERSION [mkosi options]

Needs podman, gpg, xz, and the branding, athena, and pythia repositories next to this one. Results go to build/out. With --profile test, the signed
update files go to build/updates and the image trusts a throwaway key. Otherwise they go to
build/release, and need the release key, named by DIONYSOS_SIGNING_KEY. The image of the
USB stick is build/out/dionysos-usb_VERSION.img.
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
BUILD = REPO / "build"
# Repositories whose files go into the image.
PARTS = [REPO.parent / name for name in ("branding", "athena", "pythia")]
# The only keys an installed PC accepts. It replaces the list shipped by Debian, which trusts other projects.
KEYRING = "usr/lib/systemd/import-pubring.gpg"


def main():
    if len(sys.argv) < 2 or sys.argv[1].startswith("-"):
        sys.exit(__doc__)
    for part in PARTS:
        if not part.is_dir():
            sys.exit(f"Clone https://github.com/DionysOS-EU/{part.name} into {part}")
    testing = "test" in " ".join(sys.argv[2:]).replace("=", " ").replace(",", " ").split()
    gpg = signing_key(testing)
    trust = ["--extra-tree", "../build/test-key/tree"] if testing else []
    for folder in ("cache", "increment", "tmp", "updates", "release"):
        (BUILD / folder).mkdir(parents=True, exist_ok=True)
    subprocess.run(["podman", "build", "-q", "-t", "dionysos-mkosi", "-f", REPO / "image/Containerfile",
                    REPO / "image"], check=True)
    mounts = [option for part in PARTS for option in ("-v", f"{part}:/work/{part.name}:ro")]
    # Without network: Athena has no dependency to download.
    subprocess.run(["podman", "run", "--rm", "--network", "none", "--security-opt", "label=disable",
                    "-v", f"{BUILD}:/work/build", *mounts, "-w", "/work/athena", "-e", "CARGO_TARGET_DIR=/work/build/athena",
                    "dionysos-mkosi", "cargo", "build", "--release", "--locked"], check=True)
    subprocess.run(["podman", "run", "--rm", "--privileged", "--security-opt", "label=disable",
                    "-v", f"{REPO}/image:/work/image:ro", *mounts,
                    # mkosi 25 has no setting for the first logo: ukify, which it runs, finds it here.
                    "-v", f"{REPO}/image/ukify.conf:/usr/lib/systemd/ukify.conf:ro",
                    "-v", f"{REPO.parent}/branding/start:/usr/share/dionysos-start:ro",
                    "-v", f"{BUILD}:/work/build", "-v", f"{BUILD}/tmp:/build-tmp",
                    "-w", "/work/image", "dionysos-mkosi", "mkosi", "--image-version", sys.argv[1],
                    "--package-cache-dir", "../build/cache", "--workspace-dir", "/build-tmp", "--force",
                    *trust, *sys.argv[2:], "build"], check=True)
    publish(sys.argv[1], gpg, BUILD / ("updates" if testing else "release"))
    usb(sys.argv[1])


def signing_key(testing):
    """Return the gpg command that signs updates, after checking that the image trusts its key."""
    if testing:
        # A throwaway key: anyone who can write to build/ can sign with it.
        home, trusted = BUILD / "test-key/private", BUILD / "test-key/tree" / KEYRING
        if not trusted.exists():
            home.mkdir(parents=True, mode=0o700)
            trusted.parent.mkdir(parents=True)
            subprocess.run(["gpg", "--homedir", home, "--batch", "--quiet", "--passphrase", "", "--quick-gen-key",
                            "DionysOS TEST updates", "ed25519", "sign", "never"], check=True)
            subprocess.run(["gpg", "--homedir", home, "--batch", "--output", trusted, "--export"], check=True)
        return ["gpg", "--homedir", home, "--batch"]
    trusted, key = REPO / "image/mkosi.extra" / KEYRING, os.environ.get("DIONYSOS_SIGNING_KEY")
    if not (REPO / "image/mkosi.extra/usr/lib/sysupdate.d").is_dir():
        sys.exit("No update server yet: a PC installed from this image would never be updated")
    if not trusted.exists():
        sys.exit("No release key yet: only --profile test can be built")
    if not key:
        sys.exit("Set DIONYSOS_SIGNING_KEY to the fingerprint of the release key")
    return ["gpg", "--local-user", key]


def usb(version):
    """Make the USB stick image: the same system, started with dionysos.live, and an installer."""
    stage = BUILD / "usb"
    shutil.rmtree(stage, ignore_errors=True)
    (stage / "repart.d").mkdir(parents=True)
    (stage / "repart.d/10-start.conf").write_text(
        "[Partition]\nType=esp\nFormat=vfat\nCopyFiles=/work/build/usb/start:/\nSizeMinBytes=512M\nSizeMaxBytes=512M\n")
    (stage / "repart.d/20-system.conf").write_text(
        f"[Partition]\nType=root\nLabel=dionysos-live_{version}\nReadOnly=yes\nCopyBlocks=/work/build/usb/system.raw\n")
    subprocess.run(["podman", "run", "--rm", "--security-opt", "label=disable", "-v", f"{REPO}/tools:/work/tools:ro",
                    "-v", f"{BUILD}:/work/build", "-w", "/work/build/usb", "dionysos-mkosi",
                    "sh", "/work/tools/usb.sh", version], check=True)
    shutil.rmtree(stage)


def publish(version, gpg, folder):
    """Prepare the files an installed PC downloads to update itself."""
    out = BUILD / "out"
    if folder.name == "release":
        # The signature covers this version only, never a file left by another build.
        for path in folder.iterdir():
            path.unlink()
    root = folder / f"dionysos_{version}.root.xz"
    # systemd 257 cannot unpack zstd, and would write the archive itself to the disk.
    with root.open("wb") as archive:
        subprocess.run(["xz", "-T0", "-1", "-c", out / f"dionysos_{version}.root.raw"], stdout=archive, check=True)
    shutil.copy(out / f"dionysos_{version}.efi", folder)
    names = sorted(path.name for path in folder.iterdir() if path.name.startswith("dionysos_"))
    with (folder / "SHA256SUMS").open("w") as sums:
        subprocess.run(["sha256sum", *names], cwd=folder, stdout=sums, check=True)
    subprocess.run([*gpg, "--yes", "--output", folder / "SHA256SUMS.gpg", "--detach-sign", folder / "SHA256SUMS"],
                   check=True)


if __name__ == "__main__":
    main()
