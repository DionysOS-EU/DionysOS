# RFC 0001: move the base from openSUSE Leap to Debian

- **Status**: accepted by the maintainer on 2026-12-22
- **Replaces**: Layer 1 and the build chain of `docs/ARCHITECTURE.md`

## Why

DionysOS defends European digital sovereignty. Its base should not depend on one company. Leap reuses packages built by SUSE. Debian is run by its volunteers under its own constitution; companies can donate, none of them decides.

Self-repair stays a requirement. Leap provides rollback, Debian does not, so DionysOS assembles it from standard systemd parts.

## How it works

The system is one compressed read-only image. The disk holds:

| Partition | Content |
| --- | --- |
| Start partition | One start file per version (kernel, first-stage system, options) |
| Slot A, slot B | Two complete versions of the system |
| State | Personal files, settings, applications |

1. Our build takes the current Debian stable packages, adds the DionysOS layer, and produces a new image.
2. `systemd-sysupdate` writes it into the free slot. The running version is not touched.
3. The new start file gets two attempts. `systemd-boot` counts them before the kernel starts.
4. Reaching the login screen confirms the version. Otherwise the PC restarts, and after two failures the previous version starts again.

Settings changed on the PC live in an overlay above `/etc`, so a new image can change a default without erasing a personal choice.

## Following Debian

- DionysOS never forks a Debian package. It adds files, and removes or hides what beginners do not need.
- Security updates: rebuild the image from `trixie` and its security repository, test in the VM, publish.
- Next Debian release: change `Release=` in `image/mkosi.conf`, rebuild, run the same tests. Installed PCs receive it as an ordinary update with the same way back.

## What it costs

- We publish images and must sign them. A PC receives a security fix only once we have rebuilt. This needs an automatic build and at least two people able to publish.
- Updates are larger than package updates.
- Plasma 6.3 instead of 6.6.
- System packages cannot be added one by one on an installed PC. Applications come as Flatpaks.
- The installer, Secure Boot signing, disk encryption, and NVIDIA drivers have to be solved again.

## Alternatives

- **Stay on Leap**: worked in our tests, rejected because of its dependence on SUSE.
- **Fedora Kinoite**: same qualities, depends on Red Hat.
- **Debian with Btrfs snapshots and `apt`**: closer to a normal Debian, but the update runs on the live system, and a kernel failure is not detected.

## Conditions before replacing the Leap files

All three were met in the test VM on 2026-12-22 (`docs/TESTS.md`).

1. An ordinary update keeps files and settings.
2. A version without a login screen is replaced without help.
3. A version whose kernel or first stage fails is replaced without help.
