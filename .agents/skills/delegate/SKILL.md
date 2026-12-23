---
name: delegate
description: Write a contract for another agent (Gemini through agy, or a subagent) and check its work. Use it before delegating any task in this repository.
---

# Delegate a task

Delegate one deliverable at a time, when its result can be checked. Keep structural decisions, commits, and pushes.

```markdown
# Contract: <deliverable>

Read AGENTS.md first.

Context: <what exists and why this is needed, in 2 or 3 lines>
Files you may edit: <exact paths>
Do: <numbered steps, with verified facts and their source>
Do not: run git, edit another file, add a dependency, guess a package name or key.
Check: <exact commands and expected result>
Report: files changed, commands with output, what was not verified. If blocked, stop and say why.
```

Afterwards:

1. Read the whole diff, not only the report.
2. Run the checks again yourself. For `image/`, use the `test-vm` skill.
3. Fix or reject the work, then commit.
