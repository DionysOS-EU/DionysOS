# RFC 0002: a USB stick that starts the real system and copies it

- **Status**: in use. The test with a real Windows (point 3 below) remains

## What the user sees

They start the PC on the USB stick and get the DionysOS desktop, without installing anything. An "Install" window asks five things: language and keyboard, network, account, look of the desktop, where to install. Then it copies the system and offers to restart.

## How it works

The USB stick holds the same system as an installed PC, byte for byte. A start option, `dionysos.live`, makes it forget everything when the PC is turned off.

| On the stick | Role |
| --- | --- |
| Start partition | Start file with `dionysos.live`, and the ordinary start file to be copied |
| System | Same content as slot A of an installed PC, under another label so the two are never confused |
| Initial state | Copied to the new disk. During a trial, changes go to memory |

`systemd-repart` prepares the disk. Two properties decide this choice:

- it **only adds partitions in free space**, and never moves, shrinks, or formats an existing one unless told to empty the disk;
- it can say what it would do (`--dry-run=yes`), so the window shows the real plan before anything is written.

| Choice in the window | What happens |
| --- | --- |
| Next to Windows | Partitions are added in the free space. Windows' start partition is kept, and ours is separate because Windows' own is too small |
| Whole disk | The disk is emptied, after its name, size, and content are shown and confirmed |

Free space is made from Windows, with its own tool: the safest one for its disk, and it handles BitLocker. The window explains it when space is missing. Later, Argo will prepare it.

Encryption is offered for the state partition, with a recovery key to write down. The system itself is public and does not need it.

## Rules

1. The selected disk is identified by its serial number, not by a name such as `sda`, which can change.
2. "Whole disk" is never preselected when the disk contains anything.
3. If the plan touches an existing partition in the "Next to Windows" mode, the installer stops.
4. Every release runs the installation tests, including a disk that contains Windows.

## Alternatives

- **Calamares**: used by many systems and by Debian's live images. It installs packages or unpacks files onto a classic disk; our layout, slots, and start files would need custom modules, and it brings many dependencies.
- **Debian's installer**: installs packages, not an image.

## To prove before acceptance

1. Whole-disk installation in the VM starts, updates, and repairs itself.
2. On a disk with existing partitions, their content is identical before and after (compared by hash).
3. With a real Windows 11 in a VM: Windows still starts.
