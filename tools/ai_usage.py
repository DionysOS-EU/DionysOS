#!/usr/bin/env python3
"""Publish AI token usage and API-equivalent cost per model.

Reads local Claude Code and Antigravity CLI (agy) session files. Makes no network call.
"""
import json
import re
import sqlite3
import subprocess
from collections import Counter, defaultdict
from pathlib import Path

# USD per million tokens (input, cached input, output), checked 2026-12-22:
# https://platform.claude.com/docs/en/about-claude/pricing
# https://ai.google.dev/gemini-api/docs/pricing
MODELS = {
    "claude-fable-5-2": ("Claude Fable 5.2", 8, 0.20, 40),
    "claude-opus-5-6": ("Claude Opus 5.6", 4, 0.20, 20),
    "claude-opus-5-5": ("Claude Opus 5.5", 4, 0.20, 20),
    "claude-sonnet-5-6": ("Claude Sonnet 5.6", 2, 0.10, 10),
    "claude-sonnet-5-5": ("Claude Sonnet 5.5", 2, 0.10, 10),
    # Haiku costs more when one request exceeds 100,000 tokens: see claude_sessions.
    "claude-haiku-5-5-long": ("Claude Haiku 5.5 (long)", 0.50, 0.05, 2.50),
    "claude-haiku-5-5": ("Claude Haiku 5.5", 0.10, 0.01, 0.50),
    "gemini-4-carbon": ("Gemini Carbon", 4, 0.20, 20),
    "gemini-4-neon": ("Gemini Neon", 3, 0.15, 15),
    "gemini-4-hydrogen": ("Gemini Hydrogen", 1.50, 0.075, 7.50),
    "gemini-helium": ("Gemini Helium", 1.50, 0.075, 7.50),
}
START, END = "<!-- ai-usage:start -->", "<!-- ai-usage:end -->"
ENGLISH = "| Model | Input tokens | Cached input | Output tokens | Price |"
TABLES = {
    "README.md": ENGLISH,
    "docs/AI_LOG.md": ENGLISH,
}


def model_info(model):
    return next((info for prefix, info in MODELS.items() if model.startswith(prefix)), None)


def json_lines(path):
    for line in path.read_text(encoding="utf-8").splitlines():
        try:
            yield json.loads(line)
        except ValueError:
            continue  # The running session may be writing its last line.


def previous_folders():
    """Former paths of this clone, whose logs still count: git config --add ai-usage.previousFolder PATH"""
    return subprocess.run(["git", "config", "--get-all", "ai-usage.previousFolder"],
                          capture_output=True, text=True).stdout.splitlines()


def claude_sessions(root, home):
    project = home / ".claude/projects" / re.sub(r"[^A-Za-z0-9]", "-", str(root))
    for path in project.glob("*.jsonl"):
        # A message is written once per content block, so keep only its last usage entry.
        messages = {}
        for source in [path, *project.glob(f"{path.stem}/**/*.jsonl")]:
            for entry in json_lines(source):
                message = entry.get("message")
                if isinstance(message, dict) and message.get("usage"):
                    messages[message["id"]] = message
        models = defaultdict(Counter)
        for message in messages.values():
            usage = message["usage"]
            written = usage.get("cache_creation_input_tokens", 0)
            hour = usage.get("cache_creation", {}).get("ephemeral_1h_input_tokens", 0)
            cached = usage.get("cache_read_input_tokens", 0)
            model = message["model"]
            if model.startswith("claude-haiku-5-5") and usage["input_tokens"] + written + cached > 100_000:
                model = "claude-haiku-5-5-long"
            models[model].update(
                input=usage["input_tokens"] + written,
                cached=cached,
                output=usage["output_tokens"],
                # Cache writes cost 1.25x input for five minutes and 2x for one hour.
                surcharge=(written - hour) * 0.25 + hour)
        yield path.stem[:8], models


def agy_sessions(root, home):
    agy = home / ".gemini/antigravity-cli"
    workspace = re.compile(re.escape(f"file://{root}".encode()) + rb"(?![\w/.-])")
    for path in (agy / "conversations").glob("*.db"):
        db = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
        try:
            metadata = db.execute("SELECT data FROM trajectory_metadata_blob").fetchone()
        finally:
            db.close()
        transcript = agy / "brain" / path.stem / ".system_generated/logs/transcript.jsonl"
        if not metadata or not workspace.search(metadata[0]) or not transcript.is_file():
            continue
        models = defaultdict(Counter)
        for step in json_lines(transcript):
            if "output_tokens" in step:
                models[step["model"]].update(input=step["input_tokens"], output=step["output_tokens"],
                                             cached=step.get("cache_read_tokens", 0))
        yield path.stem[:8], models


def price(model, tokens):
    info = model_info(model)
    if not info:
        return None
    _, fresh, cached, output = info
    billed_input = tokens["input"] + tokens.get("surcharge", 0)
    return (billed_input * fresh + tokens["cached"] * cached + tokens["output"] * output) / 1e6


def table(header, sessions):
    totals, prices = defaultdict(Counter), defaultdict(list)
    for models in sessions.values():
        for model, tokens in models.items():
            name = (model_info(model) or [model])[0]
            totals[name].update(tokens)
            prices[name].append(price(model, tokens))
    lines = [header, "| --- | ---: | ---: | ---: | ---: |"]
    for name, tokens in sorted(totals.items()):
        cost = "n/a" if None in prices[name] else f"{sum(prices[name]):.2f} $"
        lines.append(f"| {name} | {tokens['input']:,} | {tokens['cached']:,} | {tokens['output']:,} | {cost} |")
    return "\n".join(lines)


def main():
    root = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
    # Keyed by session, so repeated runs and other contributors' machines never double count.
    store = root / "docs/ai-usage.json"
    sessions = json.loads(store.read_text(encoding="utf-8")) if store.exists() else {}
    folders = [root, *previous_folders()]
    found = [session for folder in folders for session in claude_sessions(folder, Path.home())]
    for session, models in [*found, *agy_sessions(root, Path.home())]:
        used = {model: tokens for model, tokens in models.items() if tokens["output"]}
        if used:
            sessions[session] = used
    store.write_text(json.dumps(sessions, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    for name, header in TABLES.items():
        text = (root / name).read_text(encoding="utf-8")
        before, rest = text.split(START)
        after = rest.split(END)[1]
        (root / name).write_text(f"{before}{START}\n{table(header, sessions)}\n{END}{after}", encoding="utf-8")


if __name__ == "__main__":
    main()
