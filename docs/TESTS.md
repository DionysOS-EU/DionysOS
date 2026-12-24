# Test results

What was really checked, and how. Everything here was run in a QEMU/KVM virtual machine by an AI agent, with a simulated mouse and keyboard, and the screenshots looked at one by one. **Nothing has been tested on a real PC yet, nor by a person who is not a developer.**

## Today

The [report of version 84](reports/84.md) is written by `tools/report.py`. This page keeps what takes longer to check: installation, updates, breakdowns. 4 processors, 6 GB of memory, no graphics card.

| Part | Result | Checked on version |
| --- | --- | --- |
| Start to the login screen | 5.7 to 9 s, no failed service. The logo from the first second, then a line that paints itself; no text of ours | 51, 71 |
| First login of a new account | About 4.5 s from the password to the desktop, covered by the painting | 51 |
| Following logins | 2.6 s | 51 |
| Black screens, filmed at 30 frames per second, with the graphics card of the host | When Linux starts: one frame, against 0.8 s on version 79. Before the login screen: 0.3 to 0.4 s, against 0.5 s. After the password: 0.2 to 0.4 s over 5 logins, against 0.7 s, and 1.4 s for the first one | 81, 82 |
| Text at power off | None on one power off, looked at frame by frame. Before, one line of system text for an instant | 81 |
| Ctrl+Alt+F1 to F12 | Nothing happens. On version 81 the picture of the desktop stayed, and the PC looked frozen | 82 |
| Login screen | Takes the picture and color of each account, and changes when another one is chosen | 52 and working files |
| Painted and simple desktop, dark and light, colors from the picture or fixed | Pass. Two problems fixed: a color stayed after changing the picture, and the last of several quick choices was lost | 53, 54 |
| Personal photo as the wallpaper, chosen with the mouse, with an apostrophe, a comma, `#`, and `%` in its name | Pass. Deleted or moved, the default picture replaces it on the desktop, the lock screen, and the loading screen; back in its place, it returns at the next login. Before, the desktop was black in both cases | 84, lock screen on working files |
| Installation from the USB stick on an empty disk, with the mouse | Pass, in less than 35 s. The look chosen in the installer is the one of the new account. The file that holds the password is deleted | 72, 77 |
| Installation in another language than the one of the USB stick | Pass, every page and the new account in English | 75 |
| First name that is also an account of the system, such as Bin | Pass. On version 75 the installation stopped after the disk was erased | 77 |
| Movement, with the graphics card of the host: login, menus, pages, windows, notifications, Files, installer, lock and power screens | Looked at frame by frame, at 30 frames per second. Turned off in the installer, it stays off in the new account | 73 to 78 |
| Enter pressed on the lock screen before the password | Pass. On version 77 it counted as a wrong password, and the right one was refused for 3 s | 78 |
| Installation beside a disk laid out like Windows 11 | Pass, Windows' partitions identical before and after. That disk is an imitation | 34 |
| Taskbar, Start menu, search, pinned apps | Pass | 48, 53 |
| Lock and power screens | Pass | 47 |
| Unlock after an automatic lock | Pass. On version 68 the password was ignored after it | 71 |
| Shut down with an unsaved file | The app asks, nothing is lost | 47 |
| Installation of an app from the welcome screen | Pass, about six minutes on a slow connection | 21 |
| 1024 × 768, 1280 × 800, 1920 × 1080, 3840 × 2160 | Pass. Very small in 4K at 100 % | 48 |
| Idle desktop | Plasma uses 0.2 % of one core | 47 |
| Memory on the desktop, no app open | 1,156 MB in use (`free`) | 53 |

## Updates and self-repair

| What happens | Result | Version |
| --- | --- | --- |
| Update without a signature, changed after signing, signed by an unknown key, or changed by one byte | Refused, disk unchanged | 10, 11 |
| Genuine update | Pass: installed in about a minute, confirmed after the restart. File, look, and previous version kept | 52 to 53, 53 to 57, 57 to 58 |
| Power cut at 19 % of the update, or restart during it | The current version starts, the update can start again | 11 |
| Version without a login screen | Two attempts, then the previous version comes back alone, about three and a half minutes after the restart. File kept | 55, back to 53 |
| Message "Your PC repaired itself" | Shown | 6 |
| Version whose kernel crashes | Same, about 40 s after the restart | 6 |
| Return to the previous version by choice, with Repair | Pass, file kept | 6 |

## Known problems

- The screen is black for 0.3 to 0.4 s before the login screen, 0.2 to 0.4 s after the password, and 0.3 s when the session is locked.
- At the first logout after a change of picture, the previous one shows for less than a second.
- The window to choose a personal photo is the plain one of Qt: titled "Qml Runtime", and the chosen line is hard to read.
- Once, on version 78, the PC did not power off within 45 s after the session had closed. The 14 next attempts took 2.2 s. Cause unknown.
- Without a graphics card, windows and menus appear without movement: KWin turns it off.
- Files, Settings, and the Store still look like KDE.

## Not tested

A real PC, Secure Boot, NVIDIA, a laptop on battery, a real Windows next to DionysOS, BitLocker, several screens, an upright screen, a touch screen, a screen reader, a full disk, a real network capture, a power cut at the other steps of an update, a server that keeps offering an old list.

## How times are measured

Taking screenshots as PNG files slows the virtual machine down: filmed that way, the first login took 7.1 s instead of 3.9 s from the start of the session. The times above come from the system journal, or from uncompressed screenshots, which change nothing measurable (3.85 s).
