# Roadmap

What is left before a young Windows user can install DionysOS and keep it. No dates: a milestone ends when its exit criteria are met.

`[M]` needs a maintainer (money, accounts, law, taste, a real PC). `[A]` can be prepared by an AI agent and reviewed. `R1`, `R2`… point to the [risks](#risks).

| Milestone | Result | Status |
| --- | --- | --- |
| M0 | People want it | **Nobody met yet** |
| M1 | It installs, updates, and repairs itself | Works in a virtual machine. No real PC, no public server |
| M2 | A Windows user understands it alone | In progress |
| M3 | A public beta that is safe beside Windows | |
| M4 | Version 1.0, then the tools | |

What is done, approved, and next is in [STATUS.md](STATUS.md).

## M0: do people want it?

- [ ] `[M]` Three to five friends who are not technical try the VM, one at a time ([USER_TEST.md](USER_TEST.md)). No installer is published before the first session.
- [ ] `[M]` Ten young Windows users say what would make them leave Windows, and what would bring them back within a week.
- [ ] `[M]` Try Zorin OS, Bazzite, and Aurora on a real PC, then write in one sentence what DionysOS does better (R12).
- [x] Base system: Debian ([RFC 0001](RFC/0001-debian-base.md)).

**Done when** the first session is summarized without names in [TESTS.md](TESTS.md) and its main problems are fixed or listed here.

## M1: installs, updates, repairs itself

- [x] Two complete systems on the disk, automatic return after a failed update, signed updates.
- [x] USB stick that installs, alone or beside Windows, without changing existing partitions.
- [x] Processor, graphics, Wi-Fi, sound, and printer support in the image. Not tested on a real PC.
- [ ] `[M]` The two release keys ([RELEASING.md](RELEASING.md)). Nothing is published before them.
- [ ] `[M]` Search for the name DionysOS and those of the tools at INPI and EUIPO, classes 9 and 42 (R1). Reserve a domain.
- [ ] `[M]` Two people who can publish, with their recovery codes stored (R2).
- [ ] `[M]` One real PC: Wi-Fi, sound, sleep, Bluetooth, printer, second screen, touchpad. Then one with an NVIDIA card (R6).
- [ ] `[A]` **Independence.** Each PC carries the recipe of its system. Without a new version from us for a month, or on request, it rebuilds itself from Debian's signed packages, in the free slot, with the usual return if it does not start (R2, R3).
- [ ] `[A]` The content of the system is checked at each read (dm-verity). Today it is locked, but a change made from another system would not be seen.
- [ ] `[A]` Update server in Europe, with a `testing` channel before `stable`, and a daily check of Debian's security fixes (R3).
- [ ] `[A]` Smaller updates: 1.2 GB today, from zero again if interrupted, even on a phone connection.
- [ ] `[A]` Secure Boot without touching the firmware (R7), with the start program and kernel that Debian signs. It is also what the Linux beta of the Epic anti-cheat asks for, with a TPM 2.0 chip ([Epic](https://onlineservices.epicgames.com/news/eac-linux-v2-brings-fortnite-to-linux-in-beta)).
- [ ] `[A]` Disk encryption offered, never forced, with a recovery key to write down.
- [ ] `[A]` Installation beside a real Windows 11, with and without BitLocker (R5, R7).
- [ ] `[A]` Check-up before installing: what will work on this PC, and what will not.
- [ ] `[A]` Repair from the USB stick, files kept. "Reset this PC".
- [ ] `[A]` Power cut at every step of an update, full disk, a laptop on battery.

**Done when** a public image installs on a real PC, receives a signed update, survives a broken one alone, and leaves Windows intact.

## M2: understood without help

### Look and movement

- [x] Start, login, loading, lock, and power screens. Waiting time is covered by a painting that paints itself.
- [x] Taskbar and Start menu.
- [x] A default theme, light and dark, and 32 countries, each with a picture and its colors. Dark or light, own picture, colors from the picture or fixed. Chosen in the installer, changed in "Appearance".
- [x] Icons of our apps and folders, blue or orange like the logo, in a few brush strokes, readable at 16 px.
- [x] Windows: title bars with the buttons of Windows, opening, closing, and minimizing. Snapping still has to be looked at.
- [x] Files: "This PC" with the folders and the disk.
- [ ] `[A]` Files: copying, deleting, USB sticks, Windows disks.
- [ ] `[A]` A landscape in one style for the 30 countries that still show a painting.
- [x] Quick settings: Wi-Fi, Bluetooth, dark mode, brightness, volume. Bluetooth, battery, and sound still have to be tried on a real PC.
- [ ] `[A]` Notifications and calendar.
- [ ] `[A]` Our own Settings app, with the words of Windows users.
- [ ] `[A]` Store: what each app is for in one sentence, where it comes from, and the two gauges below.
- [ ] `[A]` Guided tour of the desktop, in one minute, that can be skipped.
- [x] Movement everywhere: windows, menus, pages, notifications, buttons, wallpaper. One switch, "Animations", turns it off.
- [ ] `[A]` Movement measured on a slow PC and on a recent one. Effects get lighter by themselves.
- [ ] `[A]` Second screen, upright screen, 125 % and 150 % sizes, 4K at the right size from the first start.
- [ ] `[A]` Cursor and sounds.

### Habits and apps

- [x] Shortcuts of Windows: `Win`, `Win+E/D/L/V`, `Win+Shift+S`, `Ctrl+Shift+Esc`.
- [ ] `[A]` Double-click on an `.exe`: propose the same app, a European one, or the website, and only then Bottles (R9).
- [x] Apps chosen in the installer, with a European equivalent beside those from elsewhere. It can be turned off.
- [x] Websites as apps, for services without one, such as Deezer.
- [ ] `[A]` LibreOffice with a ribbon, Word documents that keep their layout (compatible fonts).
- [ ] `[A]` Games: Steam, Heroic with GOG (Poland), controllers. Games that refuse Linux are listed before the installation (R9).
- [ ] `[A]` Phone, printer, scanner, headset, webcam, fingerprint reader.
- [ ] `[A]` School and work: Microsoft 365 and Teams in the browser, class portals, VPN.
- [ ] `[A]` Encrypted DNS that still opens the login page of a train or a hotel (R8).

### Two gauges for every app

Shown in Agora and in the welcome screen. A plain file, public, with a source, a date, and a reviewer for each figure. An entry older than twelve months, or without a source, shows "unknown".

| Gauge | Points |
| --- | --- |
| **Europe**, out of 100 | Head office 40, owners 30, where the data is stored 30 |
| **Discretion**, out of 100 | Starts at 100. Statistics sent by default −40, impossible to turn off −20, ads or trackers −20, account required −10, closed code −10 |

They are separate, because a European app can spy and an American one can be discreet.

### Help

- [x] Welcome screen: network, shortcuts, apps, what to do when something goes wrong.
- [ ] `[A]` Installer and welcome screen in the other European languages. 28 are offered, only French and English are translated.
- [ ] `[A]` Backup to an external disk, offered early. Repair does not bring back a deleted file.
- [ ] `[A]` Files brought from Windows: from its disk, a USB stick, or an old PC.
- [ ] `[A]` Forgotten password, shared family PC, parental controls.
- [ ] `[A]` "Report a problem": a file the person can read, then send or not (R10).
- [ ] `[A]` Screen reader, zoom, contrast, keyboard only.
- [ ] `[A]` Network capture on the first start, compared with the list in [ARCHITECTURE.md](ARCHITECTURE.md).
- [ ] `[A]` The VM tests run by themselves on each change.
- [ ] `[M]` Two weeks of daily use by a maintainer, then five Windows users alone in front of a real PC, twice.

**Done when** these people finish their tasks without help and without a terminal, and no known bug loses data.

## M3: public beta beside Windows

- [x] **Argo**, a Windows program: is this PC ready, which apps and games will work. Tested on a Windows server in the cloud, not yet on the PC of a person.
- [ ] `[A]` Argo: copy of files and bookmarks, OneDrive files that exist only online, checklist of what cannot be copied (R11).
- [ ] `[M]` Signature for Argo. Without it, Windows shows it as dangerous.
- [ ] `[A]` Creation of the USB stick, with pictures for the common brands.
- [ ] `[M]` Tests on Intel, AMD, recent and older NVIDIA cards, a laptop with two graphics cards, a PC refused by Windows 11. Public list of tested PCs.
- [ ] `[A]` **Website**, in its own repository, on GitHub Pages first: what works, what does not, download, how to go back to Windows. Moved to a European host with the domain.
- [ ] `[M]` Legal advice: Cyber Resilience Act, minors, privacy page, photos of the paintings, codecs. Budget and a place for help.
- [ ] `[A]` Security review, release checklist, way to withdraw a bad update.
- [ ] `[M]` Ten people, then a hundred, then everyone.

**Done when** the signed image passes installation, dual-boot, update, and return on every reference PC, and no tester has lost data.

## M4: 1.0, then the tools

1.0 is the beta after a full update cycle without a serious bug. No tool is required for it. Each tool has its own repository and works on other Linux systems.

1. **Athena** (Security): shows the protections of the PC and what each app contacts. Next: one click to block. Few questions, or people click "allow" without reading.
2. **Pythia** (Assistant): on the PC first, then Mistral in Europe with the person's own key. Next: a real conversation tested with a local model.
3. **Opening Windows programs**, isolated from personal files.

## After 1.0

- Every week: security fixes, tests, publication. Someone replaces the person on holiday.
- Every two years: the next Debian, delivered as an ordinary update.
- A documented way to add system packages.
- `[M]` Association or donations. If the project stops, it is announced early, with a way out.

## Risks

| | Risk | Answer |
| --- | --- | --- |
| R1 | The name or logo is taken | Search before spreading it |
| R2 | One person holds every key, or leaves | Two people everywhere |
| R3 | A security fix reaches a PC only once we have rebuilt the image | Automatic build, two people able to publish, and a PC able to rebuild itself without us |
| R4 | An update breaks the start | Two systems, automatic return |
| R5 | The installer erases Windows. The worst possible bug | Existing partitions kept by default, asked twice, tested at each release |
| R6 | NVIDIA driver missing after an update: black screen | Driver and system updated together, basic display always available |
| R7 | BitLocker, fast startup, Secure Boot, or a Windows update prevents starting | Checked before the installation, key saved first |
| R8 | Encrypted DNS blocks a public Wi-Fi | Return to the network's own, and say so |
| R9 | People expect every `.exe`, Adobe, and every online game | Said before the installation. Dual-boot offered |
| R10 | Without telemetry, failures are not seen | Voluntary reports, testers we know |
| R11 | Files or passwords lost in the move | Copies opened to check them, Windows kept until everything is confirmed |
| R12 | Good systems for Windows users exist, with more people behind them | A clear difference (M0), or help one of them |
| R13 | More code than people can review | One step at a time. Disks, updates, and security read by a second person |
| R14 | A false image or website uses our name | Own domain, signed images, one download page |
| R15 | AI: cost, wrong answers, private data | Off by default, on the PC first |

## Waiting for a decision

1. Minimum memory and disk, after measurements on real PCs.
2. Where people get help, and who answers.
3. Legal structure and money, before the beta.
