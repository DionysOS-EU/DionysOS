# AGENTS.md

Rules for every AI agent working on **DionysOS**: a European, read-only Debian + KDE Plasma desktop for people leaving Windows. If a request is ambiguous or conflicts with a rule here, ask before acting.

## Where things are

| Need | File |
| --- | --- |
| What is done, approved by the maintainer, and next | `docs/STATUS.md` |
| Milestones, tasks, exit criteria | `docs/ROADMAP.md` (M1 in progress) |
| How the system works, approved software, tools and their names | `docs/ARCHITECTURE.md` |
| Commit, branch, and PR conventions | `CONTRIBUTING.md` |
| Package list, partitions, start-up | `image/mkosi.conf`, `image/mkosi.repart/`, `image/mkosi.images/` |
| Files added to the system | `image/mkosi.extra/`, same paths as on the PC |
| Test account and deliberately broken versions | `image/mkosi.profiles/` |
| Build an image, run the VM | `tools/build.py`, `tools/vm.py`, skill `test-vm` |
| Structural decisions | `docs/RFC/NNNN-short-title.md` |
| Keys and publication | `docs/RELEASING.md` |
| Contracts for delegated agents | skill `delegate` |

Skills live in `.agents/skills/` (`.claude/skills` links to it).

## Several repositories

- **`DionysOS`** (this one): system image, installer, documentation, and test VM.
- **[`branding`](https://github.com/DionysOS-EU/branding)**: logo, icons, wallpaper, and animations. `tools/build.py` expects it next to this repository.
- **One repository per tool** (Argo, Athena, Pythia): each must also work outside DionysOS.

Before writing a file, check that it belongs here. Never copy source from one repository to another. A change that spans several repositories needs one PR in each, linked together. Ask before creating a repository.

## What you may do

- Create a branch and commit locally. Ask before every push, PR, or change to GitHub settings.
- Delegated agents (such as Gemini through `agy`) edit files only. The agent that delegated the work reviews the diff and commits.
- A maintainer's request is enough to start. External contributors need an approved issue.
- Software named in `docs/ARCHITECTURE.md` is approved. Ask before adding any other package, Flatpak, crate, binary, remote script, or GitHub Action.
- Write an RFC before a structural change: filesystem layout, security daemon, UI toolkit, image layout.

## Technical rules

- Use the standard Debian or systemd mechanism before writing code. A home-made script needs a reason that `docs/ARCHITECTURE.md` can state.
- Debian packages stay unmodified. DionysOS only adds files.
- `/usr` is replaced at every update. Desktop defaults go in `image/mkosi.extra/usr/share/dionysos/xdg/`, so they reach existing accounts without erasing a personal choice.
- Services are enabled in `system-preset/10-dionysos.preset`, never by hand in a script.
- The installer must never erase existing partitions by default.
- No custom kernel or kernel module.
- Compiled tools are written in Rust, in their own `DionysOS-EU` repositories. `unsafe` needs a written justification.
- No telemetry and no undocumented network call.
- Check package names and options against Debian 13 (Plasma 6.3, systemd 257), never guess them.

## Wording

- Write `DionysOS` exactly: `i` first, then `y`. Technical identifiers such as `dionysos-repair` are lowercase. The god is written Dionysos.
- Tool names come from Greek mythology and are listed in `docs/ARCHITECTURE.md`. Always show the plain name next to them. Do not invent others.
- The project is European. Do not call it French.
- Repository content is in English, except translated READMEs (aligned with `README.md`) and interface translations.
- User-facing text contains no Linux jargon and never asks for a terminal command. Use the wording table in `docs/ARCHITECTURE.md`.
- No Microsoft logo, icon, or brand in the product. Never promise full `.exe` compatibility.
- Never invent a test result, benchmark, or figure. Say what was not verified.

## Never commit

`notes-local/` (private drafts: do not copy their content either), secrets, personal email addresses, disk images, or model weights.

## Before each commit

Run once per clone: `git config core.hooksPath .githooks`. The hook updates the token tables; never edit them by hand.

```bash
python3 -m unittest discover -s tools
git diff --check
git grep -nE 'Dionys[O]s|D[y]onis|[@]gmail'   # must print nothing
git config user.email                        # must end with users.noreply.github.com
git commit -s
```

Test changes to `image/` in the VM before committing. Report what changed, the commands run, and anything left unverified.
