# Contributing to DionysOS

Thank you for your interest in contributing to **DionysOS**. This repository follows strict governance rules to keep the codebase readable, auditable, fast, and maintainable by a small team.

## Core rules

1. **No code without an approved issue**: Open or pick an existing issue and confirm scope with a maintainer before writing code or modifying configurations. Maintainers may open a PR directly. Unsolicited feature PRs may be closed without review.
2. **Maximum 300 changed lines per PR**: Keep Pull Requests focused and under **300 modified lines** (excluding generated or lock files). Split larger work into logical, reviewable PRs.
3. **Developer Certificate of Origin (DCO)**: Every commit must be signed off with `git commit -s` (`Signed-off-by: Name <email>`), certifying you have the right to contribute the work under EUPL-1.2 (see [developercertificate.org](https://developercertificate.org/)).
4. **No unapproved dependencies**: Never add a new Debian package, Flatpak, Rust crate, binary, or GitHub Action unless `docs/ARCHITECTURE.md` names it or a maintainer approves it.
5. **Exact project naming**: Always write **`DionysOS`** (uppercase `D`, `O`, `S`), except in technical identifiers that are lowercase by convention, such as file names. Tool names are listed in `docs/ARCHITECTURE.md`; do not invent others.
6. **Zero telemetry & privacy**: Never introduce tracking, analytics, hidden network calls, secrets, or personal email addresses. Use your GitHub `@users.noreply.github.com` address in local Git configuration if you want to keep your personal email private.
7. **Architecture changes require an RFC**: Any structural change (partitions, updates, security service, interface toolkit) must start with a proposal in `docs/RFC/`.

---

## Git workflow

Direct pushes to `main` are blocked. All changes enter `main` through reviewed Pull Requests.

### External contributors (Fork + Pull Request)

If you do not have write access to `DionysOS-EU/DionysOS`:

1. Comment on a validated issue (or open one and wait for maintainer confirmation).
2. **Fork** `https://github.com/DionysOS-EU/DionysOS` to your own GitHub account.
3. Clone your fork and add `upstream`:
   ```bash
   git clone https://github.com/<your-username>/DionysOS.git
   cd DionysOS
   git remote add upstream https://github.com/DionysOS-EU/DionysOS.git
   ```
4. Configure your local Git email (recommended: GitHub noreply):
   ```bash
   git config --local user.email "<id>+<username>@users.noreply.github.com"
   ```
5. Create a dedicated branch from `main` (never commit directly to your fork's `main`):
   ```bash
   git checkout -b feat/12-short-description
   ```
6. Make focused changes, verify them, and commit with DCO sign-off:
   ```bash
   git commit -s -m "feat(desktop): configure Windows-like keyboard shortcuts"
   ```
7. Push to **your fork** and open a Pull Request targeting `DionysOS-EU/DionysOS:main`:
   ```bash
   git push -u origin feat/12-short-description
   ```

### Team members with Write access (Branch + Pull Request)

If you are a member of `DionysOS-EU` with `Write` access:

1. Never push directly to `main` (branch protection enforces PRs and at least 1 maintainer approval).
2. Pull the latest `main` and create a feature/fix branch directly in the repository:
   ```bash
   git checkout main && git pull --ff-only origin main
   git checkout -b fix/18-wrong-keyboard
   ```
3. Commit with DCO sign-off (`git commit -s`) and push to your branch:
   ```bash
   git push -u origin fix/18-wrong-keyboard
   ```
4. Open a Pull Request into `main` and wait for maintainer review and merge.

---

## Naming conventions

### Commit messages — Conventional Commits v1.0.0 + DCO

Use English, imperative mood, lowercase description, 72 characters max, no trailing period:

```text
<type>(<scope>): <short description>

Signed-off-by: Your Name <id+username@users.noreply.github.com>
```

Allowed types:
- `feat`: new user-facing feature or capability
- `fix`: bug fix
- `docs`: documentation only
- `perf`: startup time, memory, or runtime performance improvement
- `build`: image and build system changes
- `ci`: GitHub Actions and automation workflows
- `refactor`: code/config restructuring without behavior change
- `test`: adding or fixing tests and verification checks
- `chore`: repository maintenance, bootstrap, tooling
- `revert`: reverting a previous commit

Recommended scopes for this repository: `image`, `desktop`, `updates`, `tools`, `docs`, `rfc`, `ci`, `repo`.

For breaking changes, append `!` after the type/scope (e.g., `feat(image)!: change the partitions`) and include a `BREAKING CHANGE:` footer.

### Branch names

Use ASCII lowercase kebab-case, with the issue number when there is one:

```text
<type>/[<issue-number>-]<short-kebab-slug>
```

Examples:
- `feat/12-kde-windows-shortcuts`
- `fix/18-wrong-keyboard`
- `docs/5-rfc-disk-encryption`
- `chore/1-repo-bootstrap`

### Pull Request titles & merge policy

- PR titles must follow the same Conventional Commits format as commits.
- **Merge strategy**: Maintainers prefer **Rebase and merge** (or **Merge commit**) so every individual commit preserves its `Signed-off-by:` DCO trailer cleanly.

### Tags & releases — SemVer 2.0.0

Releases follow [Semantic Versioning 2.0.0](https://semver.org/):
- Alpha / M1–M2 milestones: `v0.1.0-alpha.1`
- Public beta (M3): `v0.2.0-beta.1`
- First stable release: `v1.0.0`

---

## Language & technical standards

- **Repository language**: Technical documentation, code, comments, commit messages, issues, and PRs are written in **English**. Translated READMEs follow `README.md`.
- **Rust for compiled tools**: The planned tools are written in **Rust** for speed, low footprint, and memory safety. Avoid `unsafe` unless strictly justified and audited.
- **No heavy binaries in Git**: Never commit `.iso`, `.raw`, `.qcow2`, or AI model weight files. Built images stay in `build/`, which Git ignores.

## AI-assisted contributions

Using AI coding assistants is allowed and openly documented in DionysOS, under three mandatory conditions:

1. **Full human understanding**: You must read, test, and understand every line you submit. Unreviewed AI dumps are rejected.
2. **Compliance with repository rules**: AI tools must follow [AGENTS.md](AGENTS.md).
3. **Transparency**: Disclose AI usage in the PR template and run `git config core.hooksPath .githooks` once. Each commit then publishes the models used, their token totals, and the equivalent API price. Only Claude Code and Antigravity CLI are supported.
