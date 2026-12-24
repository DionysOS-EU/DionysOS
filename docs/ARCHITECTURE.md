# Architecture

How DionysOS is made. The reasons for the base are in [RFC 0001](RFC/0001-debian-base.md); what was really checked is in [TESTS.md](TESTS.md).

## Principles

1. **A thin layer over Debian.** Packages come from Debian stable, unmodified. DionysOS adds settings, artwork, and a few small programs.
2. **Standard parts first.** Updates and repair rely on systemd. Our own code only answers questions systemd cannot, such as "did the login screen appear?".
3. **Read-only system, separate personal data.** Files, settings, and apps never live in the part that updates replace.
4. **Privacy by default, without annoyance.** No telemetry, no undocumented network call. A protection that breaks ordinary use is offered, not imposed.
5. **Light.** A package enters the image only if a PC needs it on the first day, drivers included.
6. **No jargon.** No message asks the user to type a command.

## The disk

| Partition | Content | Changes when |
| --- | --- | --- |
| Start partition | `systemd-boot` and one start file per version | A new version is installed |
| Slot A, slot B | Two complete systems, compressed and read-only (EROFS) | The unused slot receives the new version |
| State | `/var`, `/home`, applications, and the settings changed on this PC (overlay above `/etc`) | The PC is used |

## Updates and self-repair

1. `systemd-sysupdate` looks for a new version, checks that the list of files is signed by DionysOS, downloads the version, checks its hash, and writes it to the unused slot.
2. The user sees "Update ready". The PC never restarts by itself.
3. The new start file has two attempts. `systemd-boot` removes one before each start, so even a kernel that crashes is counted.
4. `dionysos-boot-check` waits for the login screen. If it appears, `systemd-bless-boot` confirms the version. If not, the PC restarts.
5. With no attempt left, `systemd-boot` starts the other version, and the user is told.

**Repair** lets the user do the same thing by choice.

Today a security fix from Debian reaches a PC only through a version built by this project. The [roadmap](ROADMAP.md) plans a PC that rebuilds its own system without us.

The installer uses `systemd-repart` to add our partitions, and copies the running system from the USB stick ([RFC 0002](RFC/0002-installer.md)).

Not solved yet: a public update server, a check of the content at each read, Secure Boot, disk encryption, and NVIDIA drivers.

## The desktop

KDE Plasma on Wayland, with the habits of Windows: taskbar at the bottom, Start menu with search, double-click to open, `Win+E`, `Win+D`, `Win+L`, `Win+V`, `Win+Shift+S`, `Ctrl+Shift+Esc`. Never a Microsoft logo, icon, or brand.

DionysOS defaults are placed before those of KDE and after the user's own choices (`/usr/share/dionysos/xdg`), so a new default reaches existing accounts without erasing a preference.

| Technical part | Words shown to the user | In French |
| --- | --- | --- |
| New system version | Update | Mise à jour |
| Previous slot | Repair | Réparation |
| KDE Discover, Flatpak | Store | Magasin |
| Plasma System Monitor | Task Manager | Gestionnaire des tâches |

**Look.** `dionysos-theme` changes light or dark, the picture, the accent color, the place of the menu, and whether strokes are painted. The strokes are gray pictures that take the accent color. `image/style` is a small Qt style on top of KDE's Breeze: it draws the stroke behind the chosen place in Files. Line icons take the accent through the class `ColorScheme-Accent`, which Plasma fills; app icons keep their own colors. The choice is kept in `~/.config/dionysosrc`; "Animations" is the setting of KDE, so that every app follows it. "Appearance" and the installer are windows in front of it. The login screen cannot read an account's settings, so each account leaves a few of them in `/var/lib/dionysos/look`; that screen only opens our own pictures.

**Start and loading.** The start file only holds the drivers that open the disk, and the start screen. It shows the logo itself in the first second (`image/ukify.conf`). Plymouth then draws the same logo at the same place, with a line that paints itself, until the login screen; the loading screen then shows the picture at night while Plasma gets ready, and the wallpaper paints the day once that screen is gone, so that a fast PC never cuts the painting. The interface files are compiled when the image is built, not at the first login.

**From the login screen to the desktop.** SDDM closes the login screen before the session draws. For about half a second, the screen belongs to the kernel, which shows black. So the login screen saves its picture, without the name or the clock, in `/run/dionysos-night`, and `keep-night` copies it to the screen of the kernel (`/dev/fb0`). The text console would erase it, and it also erased the logo at the start: `fbcon=map:9` in `image/mkosi.conf` sends that console to a screen that does not exist. There is therefore no text login behind Ctrl+Alt+F1 to F12, and these keys are turned off, by `kxkbrc` on the desktop and by `/etc/default/keyboard`, which the installer writes, on the login screen.

**Movement.** One KWin effect of ours, `dionysos-rise`, moves windows, menus, notifications, and the taskbar; it replaces two effects of KDE (`fadingpopups`, `scale`). Inside our windows, the module `DionysOS` holds the two durations and the arrival of a page. Without a graphics card, KWin shows windows without movement.

At the first login of an account, `first-start` runs before the desktop: it writes the "This PC" page, the list of places in Files, and the two icons of the desktop. The quick settings (Wi-Fi, Bluetooth, dark mode, brightness, volume) are a Plasma widget of ours, `org.dionysos.quick`.

The welcome screen opens once per account. It, the installer, and Repair are small QML windows run by Qt's own `qml6`: no toolkit is added to the image. They share their buttons, fields, and colors with the login, lock, loading, and power screens, in one QML module named `DionysOS`.

The pictures, icons, and fonts come from the `branding` repository, which the build copies as it is. Nothing is drawn during the build.

Apps are Flatpaks, installed for the whole PC. The installer, the welcome screen, and the Start menu read the same list (`catalog.js`): what people ask for, where it comes from, and a European equivalent beside the others. Nothing is preselected, and the equivalents can be hidden for good. The apps chosen in the installer arrive at the first login.

## Software

| Need | In the image | Offered |
| --- | --- | --- |
| Web | Firefox ESR, without telemetry, with uBlock Origin | Mullvad Browser (Sweden) |
| Search | Qwant (France) | Ecosia (Germany), Startpage (Netherlands) |
| DNS | The network's own, encrypted Quad9 (Switzerland) in Firefox | |
| Files, notes, pictures, documents, archives, video, calculator | KDE applications (KDE e.V., Germany) and Haruna | VLC (VideoLAN, France) |
| Office | | LibreOffice (The Document Foundation, Germany) |
| Mail | | Tuta (Germany), Thunderbird |
| Passwords | | KeePassXC, Proton Pass (Switzerland) |
| Online files | | Nextcloud (Germany), Cryptomator (Germany) |
| Maps, chat | | CoMaps, Element (United Kingdom) |
| Games, voice chat, Windows programs | | Steam, Discord (American, not open source), Bottles |

Mozilla and Valve are American. They stay because no European equivalent does the same work today, and we say so. The whole count is in [EUROPE.md](EUROPE.md).

This table approves the software it names. Anything else needs a maintainer's agreement.

## Network and privacy

| Setting | Effect |
| --- | --- |
| nftables | Nothing outside can open a connection to the PC, except to find printers and TVs |
| Avahi | Finds printers, and announces nothing about the PC |
| KDE crash reports | The part that sends them is disabled |
| Wi-Fi address | Different for each network, stable on the same one |
| Connection check | Off: no regular request to a third party |
| DNS | The network's own. Quad9 when the network gives none, and in Firefox |
| Firefox | No telemetry, no sponsored content, tracking protection, uBlock Origin |

Connections made without the user asking: system update, app updates and catalog (Flathub), time (European NTP pool), and, on Firefox's first start, uBlock Origin from Mozilla. A network capture still has to confirm this list.

## The tools

The plain name comes first, the Greek one is small underneath. They are working names until a trademark search is done.

| Plain name | Greek name | Story | State |
| --- | --- | --- | --- |
| Store | **Agora** | The market square of a Greek city | KDE Discover, with our words and a waiting window |
| Security | **Athena** | The goddess who protects the city | [Own repository](https://github.com/DionysOS-EU/athena), Rust and QML. Reads the state of the system, blocks nothing yet |
| Repair | **Ariadne** | The thread that leads back out of the labyrinth | `dionysos-repair`, in this repository |
| Assistant | **Pythia** | The oracle of Delphi | [Own repository](https://github.com/DionysOS-EU/pythia), QML. Off until asked. A model on the PC, or Mistral with the person's own key |
| Move from Windows | **Argo** | The ship that carried the Argonauts to a new land | [Own repository](https://github.com/DionysOS-EU/argo), Rust, runs on Windows |

Still to write, without a name yet: opening an `.exe` with **Bottles** (Flatpak), after offering the same app for Linux. Blocking the connections of an app needs an RFC first: writing our own network filter is a high risk for a small team, and OpenSnitch exists.

## Repository

| Path | Content |
| --- | --- |
| `image/` | Everything that makes the system: package list, partitions, files, start-up, test versions |
| `tools/` | Build an image, run it in a virtual machine, judge it (`report.py`), count the European share and AI tokens |
| `docs/` | Architecture, decisions (`RFC/`), status, roadmap, report of the last version (`reports/`), test results, translated READMEs (`readme/`) |
| `.agents/`, `.claude/`, `.githooks/`, `.github/` | Rules and automation for contributors and AI agents |

Artwork lives in [`branding`](https://github.com/DionysOS-EU/branding), and Athena, Pythia, and Argo in theirs. The build needs `branding`, `athena`, and `pythia` beside this repository.
