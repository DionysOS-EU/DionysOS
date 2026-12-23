# Status

Version 72, 23 December 2026. What is done, who checked it, and what is left.

| Word | Meaning |
| --- | --- |
| **Tested** | An AI agent did it in a virtual machine, with a simulated mouse and keyboard, and looked at the screenshots. The number is the version. Details in [TESTS.md](TESTS.md) and in the [report of version 72](reports/72.md) |
| **Approved** | Bastien, the maintainer, saw the result and accepted it |
| **Tried** | Bastien used it himself, in a virtual machine |

**No version has run on a real PC, and nobody outside the project has used one.**

## Done

| Part | Tested | Approved | Tried |
| --- | --- | --- | --- |
| Start screen: the logo, then a line that paints itself | 72 | Yes | 71 |
| Login screen and desktop, light and dark | 72 | Yes | 71 |
| Default wallpaper, by day and by night | 72 | Yes | 71 |
| Icons of the apps, in blue and orange | 72 | Yes, all of them | 71 |
| Taskbar, Start menu, search, quick settings | 53 | Yes | 71 |
| Installation from a USB stick on an empty disk | 72 | Yes, on pictures. The logo at the left was corrected afterwards, at his request | No |
| Choice of apps, with a European equivalent beside | 72 | Asked for, not reviewed line by line | No |
| Installation beside Windows, on an imitation of its disk | 34 | No | No |
| One theme for each of 32 countries | 72 | For now. The pictures will change | No |
| Signed updates, and the refusal of a changed one | 11, 58 | No | No |
| Return to the previous version when a start fails | 55 | No | No |
| Repair, to go back by choice | 6 | No | No |
| Security (Athena), Assistant (Pythia), and Argo for Windows | First versions | No | No |

The report of version 72 has 22 checks passed out of 23. The one that fails: the system does not verify its own content at each read.

## Decided by the maintainer

- The base is Debian, and the system repairs itself.
- Light by default. Start menu in the center, with search and pinned apps. The plain name of a tool comes before its Greek name.
- Icons in the blue and the orange of the logo, one color each. Blue vineyards above the sea as the wallpaper.
- Firefox is the browser. Known apps are offered, and a European equivalent beside them can be hidden.
- Disk encryption is offered and explained, never forced.
- The release key stays on his own PC. Updates will come from a European host.
- No real PC before everything is right in the virtual machine.

## Known problems

- When another language is chosen in the installer, the page of apps keeps the language of the USB stick.
- The screen is black for 0.8 s when Linux starts, 1.2 s before the login screen, and 0.5 to 2 s after the password.
- On a PC with several accounts, one account can disturb the look of another on the login screen, and go back to the previous version without an administrator.
- Files, Settings, and the Store still look like KDE.

## Left to do

Next, one step at a time, each one shown to the maintainer before the following:

1. The known problems above.
2. The menus, one by one, then the installer.
3. The list of apps: which ones collect data, and a clearer count of the European share.
4. A landscape in the style of the default wallpaper for the 30 countries that still show an old painting.
5. Speed and memory, measured on a slow PC.

Before anyone installs it:

- [ ] Content of the system verified at each read, Secure Boot, disk encryption
- [ ] Release keys, and a public update server
- [ ] Backup, and files brought from Windows
- [ ] Installation beside a real Windows 11
- [ ] One real PC: Wi-Fi, sound, sleep, Bluetooth, printer, second screen
- [ ] Search for the name DionysOS among registered trademarks
- [ ] Three to five people who are not technical try it ([how](USER_TEST.md))

The complete list, with the exit criteria of each milestone, is in the [roadmap](ROADMAP.md).
