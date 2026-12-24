<p align="center">
  <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/logo/dionysos.png" width="112" alt="DionysOS logo: a bunch of six grapes, five blue and one orange">
</p>

<h1 align="center">DionysOS</h1>

<p align="center"><strong>Your Windows habits, on a free European system that repairs itself.</strong></p>

<p align="center">English · <a href="docs/readme/README.fr.md">Français</a></p>

<p align="center">
  <img src="docs/media/desktop-en.webp" width="820" alt="The DionysOS desktop with its Start menu open, in light mode, then in dark mode: blue vineyards above the sea and an orange sun.">
</p>

DionysOS is a complete system for a PC: Start menu, taskbar, Store, and the apps you pick during the installation. No account to create, no ads, no data sent to us, nothing to pay. It is based on Debian.

<!-- europe:start -->
**51 % European, everything counted**: 95 % of the apps you see, 29 % of the online services, 29 % of the foundations. [How we count](docs/EUROPE.md)
<!-- europe:end -->

> [!IMPORTANT]
> **Not ready for your PC yet.** Version 72 installs, updates, and repairs itself in a virtual machine. It has never run on a real PC, and there is nothing to download. See [what is done, who checked it, and what is left](docs/STATUS.md).

## A bad update undoes itself

The disk holds two complete systems. An update is written to the one you are not using, while you work. If the new system does not start, the PC goes back to the other one alone. Your files, apps, and settings live apart from both and do not change.

We broke a version on purpose to check it. The PC was back about three and a half minutes after the restart, and nobody had touched it.

## You already know how to use it

The Start menu, the taskbar, the window buttons, and shortcuts such as `Win+E` are where you expect them. Type "Word" and it answers LibreOffice. Type "virus" and it opens Security. No message ever asks you to type a command.

The installer asks which apps you want, Gmail and Steam included. When a good European equivalent exists, it is on the same line. One click hides that column.

<p align="center">
  <img src="docs/media/installer-en.webp" width="640" alt="The installer, page Your apps: known apps with their country on the left, and a European equivalent for most of them on the right">
</p>

## Hard to break into

- **The system is read-only.** The apps you use cannot modify it.
- **Updates are signed.** We changed one byte in a file, and the PC refused it.
- **The firewall refuses connections from outside.** Only the search for printers and TVs gets an answer.
- **Apps from the Store run isolated** from the system.

Secure Boot, disk encryption, and a check of the system at each read are still missing. The Security window says so too:

<p align="center">
  <img src="docs/media/security-en.webp" width="640" alt="The Security window: system locked, no open door, disk not encrypted, start not checked, and the apps that use the Internet">
</p>

## Make it yours

Light or dark, your own photo, colors taken from the picture or fixed. The themes cover 32 European countries, each with its picture and its colors.

<p align="center">
  <img src="docs/media/appearance-en.webp" width="640" alt="The Appearance window: light or dark, color, painted touch, size, and the themes with their country">
</p>

## European, and owned by nobody

We take the European app or service when a good one exists, and we [list every part](docs/EUROPE.md), the others included.

DionysOS does not depend on one company or one country. The code is open under the EUPL, the public licence of the European Union. The base, [Debian](https://www.debian.org), has been made by volunteers from all over the world since 1993. Anyone can build DionysOS, sign it with their own key, and continue without us.

One weak point remains: security fixes reach a PC through the versions that this project builds. A PC that rebuilds its system from Debian's own packages is an idea on the [roadmap](docs/ROADMAP.md), not a feature.

## The tools

| | Name | What it does | State |
| --- | --- | --- | --- |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/agora.png" width="36" alt=""> | **Store** · Agora | Find and install apps | KDE Discover, adapted |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/athena.png" width="36" alt=""> | **Security** · [Athena](https://github.com/DionysOS-EU/athena) | Show whether the PC is protected, and which apps go online | First version |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/ariadne.png" width="36" alt=""> | **Repair** · Ariadne | Go back to the previous version of the system | First version |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/pythia.png" width="36" alt=""> | **Assistant** · [Pythia](https://github.com/DionysOS-EU/pythia) | Answer questions, on your PC or at Mistral in France. Off until you ask | First version |
| <img src="https://raw.githubusercontent.com/DionysOS-EU/branding/main/icons/argo.png" width="36" alt=""> | **[Argo](https://github.com/DionysOS-EU/argo)**, for Windows | Say what will work before you move | First version |

## What will not work

Some online games refuse every system other than Windows because of their anti-cheat software. Some professional programs, such as recent Adobe products, do not run. The firmware of Wi-Fi and graphics chips comes closed from its makers, as on every system.

## Try it in a virtual machine

For developers, on Linux with KVM, QEMU, Podman, and Python. The four folders must be side by side.

```bash
for name in DionysOS branding athena pythia; do git clone https://github.com/DionysOS-EU/$name; done
cd DionysOS
tools/build.py 1 --profile test   # builds the image in a container
./run.sh                          # opens it in a window; account test, password test
```

`./run.sh installer` starts from the USB stick with an empty virtual disk. Your own disks are never opened.

## Take part

[Status](docs/STATUS.md) · [Roadmap](docs/ROADMAP.md) · [Architecture](docs/ARCHITECTURE.md) · [Tests](docs/TESTS.md) · [Contributing](CONTRIBUTING.md) · [Report a security problem](SECURITY.md) · [Logo, icons, and pictures](https://github.com/DionysOS-EU/branding)

## Made with AI, in the open

AI agents write much of the code, texts, and drawings, under [written rules](AGENTS.md). A maintainer decides and answers for the result. What it has used so far, at public API prices ([details](docs/AI_LOG.md)):

<!-- ai-usage:start -->
| Model | Input tokens | Cached input | Output tokens | Price |
| --- | ---: | ---: | ---: | ---: |
| Claude Haiku 5.5 | 165,766 | 125,354 | 28,281 | 0.04 $ |
| Claude Opus 5.6 | 9,214,059 | 318,356,730 | 2,498,417 | 186.71 $ |
| Claude Sonnet 5.6 | 674,539 | 7,198,749 | 91,002 | 3.32 $ |
| Gemini Hydrogen | 49,689 | 95,111 | 6,406 | 0.13 $ |
| Gemini Neon | 376,867 | 2,558,421 | 95,808 | 2.95 $ |
<!-- ai-usage:end -->

## License

Code: [EUPL-1.2](LICENSE). The name and the logo are covered by the [trademark policy](TRADEMARK.md). DionysOS is an independent project, not affiliated with Debian, KDE, or the European Union.
