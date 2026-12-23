# Security Policy

## Reporting a vulnerability

**Do not open a public GitHub issue for security vulnerabilities.**

Report security issues privately using **GitHub Private Vulnerability Reporting** in this repository:

1. Open the **Security** tab of `https://github.com/DionysOS-EU/DionysOS`.
2. Select **Advisories** -> **Report a vulnerability**.
3. Include a clear description of the issue, affected files or versions, reproduction steps, and potential impact.

If Private Vulnerability Reporting is temporarily unavailable, open a public issue that only asks for a private contact channel. Do not include any detail about the vulnerability.

## Scope

In scope for this repository:
- The system image: package choice, settings, updates, and self-repair (`image/`).
- Build and automation scripts (`tools/`, `.github/`).
- Future DionysOS tools (in their respective `DionysOS-EU` repositories).

Out of scope (report directly to upstream maintainers):
- Linux kernel and Debian packages -> [Debian Security Team](https://www.debian.org/security/).
- KDE Plasma desktop components -> KDE Security Team.
- LibreOffice, Firefox, Mullvad Browser, Wine, Bottles, Ollama, or Mistral AI services -> respective upstream security teams.

If an upstream vulnerability is worsened by a DionysOS default configuration, report it to us privately as well.

## Response & coordinated disclosure

DionysOS is maintained by a small volunteer/student team. We aim to:
- Acknowledge private reports within **7 days**.
- Assess severity and share a remediation plan or status update within **14 days**.
- Coordinate public disclosure once a fix or mitigation is available and tested.

Please avoid publicly disclosing details until maintainers have had a reasonable window to ship a fix.
