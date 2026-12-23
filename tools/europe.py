#!/usr/bin/env python3
"""Count the European share of DionysOS from docs/europe.json, and write it in both README files."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXTS = {
    "README.md": "**{total} % European, everything counted**: {apps} % of the apps you see, {services} % of the online services, {base} % of the foundations. "
                 "[How we count](docs/EUROPE.md)",
    "docs/readme/README.fr.md": "**Européen à {total} %, tout compris** : {apps} % des applications que vous voyez, {services} % des services en ligne, "
                                "{base} % des fondations. [Comment nous comptons](../EUROPE.md)",
}


def share(parts):
    return sum(count for *_, country, count in parts if country) / sum(count for *_, count in parts)


def european(parts):
    """The United States are the only country outside Europe in the list."""
    return [[name, owner, country if country != "us" else None, count] for name, owner, country, count in parts]


def main():
    groups = json.loads((ROOT / "docs/europe.json").read_text())
    rule = groups.pop("rule")
    shares = [share(european(parts)) for parts in groups.values()]
    apps, services, base = (round(100 * value) for value in shares)
    numbers = {"total": round(100 * sum(shares) / len(shares)), "apps": apps, "services": services, "base": base}
    for name, text in TEXTS.items():
        path = ROOT / name
        before = path.read_text()
        after, count = re.subn(r"(<!-- europe:start -->\n).*?(<!-- europe:end -->)", lambda mark: mark[1] + text.format(**numbers) + "\n" + mark[2], before, flags=re.S)
        assert count == 1, name
        path.write_text(after)
    lines = ["# European share", "", f"**{numbers['total']} %**, the average of the three groups below. {rule}", "",
             "Written by `tools/europe.py` from [europe.json](europe.json). A mistake? Correct that file."]
    for (group, parts), value in zip(groups.items(), shares):
        lines += ["", f"## {group}: {round(100 * value)} %", "", "| Part | Who | European |", "| --- | --- | --- |"]
        lines += [f"| {name} | {owner} | {'Yes' if country else 'No'} |" for name, owner, country, _ in european(parts)]
    (ROOT / "docs/EUROPE.md").write_text("\n".join(lines) + "\n")
    print(numbers)


if __name__ == "__main__":
    main()
