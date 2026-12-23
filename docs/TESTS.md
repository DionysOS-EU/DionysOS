# Test results

What was really checked, and how. Everything here was run in a QEMU/KVM virtual machine by an AI agent, with a simulated mouse and keyboard, and the screenshots looked at one by one. **Nothing has been tested on a real PC yet, nor by a person who is not a developer.**

## Today

The [report of version 72](reports/72.md) is written by `tools/report.py`. This page keeps what takes longer to check: installation, updates, breakdowns. 4 processors, 6 GB of memory, no graphics card.

| Part | Result | Checked on version |
| --- | --- | --- |
| Start to the login screen | 5.7 to 9 s, no failed service. The logo from the first second, then a line that paints itself; no text of ours | 51, 71 |
| First login of a new account | About 4.5 s from the password to the desktop, covered by the painting. 1.2 to 2 s of black before it | 51 |
| Following logins | 2.6 s | 51 |
| Login screen | Takes the picture and color of each account, and changes when another one is chosen | 52 and working files |
| Painted and simple desktop, dark and light, colors from the picture or fixed | Pass. Two problems fixed: a color stayed after changing the picture, and the last of several quick choices was lost | 53, 54 |
| Installation from the USB stick on an empty disk, with the mouse | Pass, under 30 s. The look chosen in the installer is the one of the new account. The file that holds the password is deleted | 72 |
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

- The screen is black for 0.8 s when Linux takes over from the start file, 1.2 s before the login screen, and 0.5 to 2 s after the password.
- One line of system text for an instant at power off.
- KWin turns its movements off without a graphics card: movements of windows were only looked at in slow motion on version 36.
- Files, Settings, and the Store still look like KDE.
- When another language is chosen in the installer, the page of apps keeps the language of the USB stick.

## Not tested

A real PC, Secure Boot, NVIDIA, a laptop on battery, a real Windows next to DionysOS, BitLocker, several screens, an upright screen, a touch screen, a screen reader, a full disk, a real network capture, a power cut at the other steps of an update, a server that keeps offering an old list.

## How times are measured

Taking screenshots as PNG files slows the virtual machine down: filmed that way, the first login took 7.1 s instead of 3.9 s from the start of the session. The times above come from the system journal, or from uncompressed screenshots, which change nothing measurable (3.85 s).
