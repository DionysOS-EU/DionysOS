#!/usr/bin/env python3
"""The catalog of apps offered in the installer, the welcome screen, and the Start menu."""
import json
import re
import unittest
from pathlib import Path

MODULE = Path(__file__).resolve().parent.parent / "image/mkosi.extra/usr/lib/x86_64-linux-gnu/qt6/qml/DionysOS"
CATALOG = json.loads((MODULE / "catalog.js").read_text().split("const catalog =")[1])
TEXTS = (MODULE / "apps.js").read_text()
# European Union, and the other countries of our themes.
EUROPE = set("at be bg hr cy cz dk ee fi fr de gr hu ie it lv lt lu mt nl pl pt ro sk si es se no ch gb ua is".split())


class Apps(unittest.TestCase):
    def test_every_app_can_be_installed(self):
        for name, app in CATALOG["apps"].items():
            self.assertRegex(name, r"^[a-z0-9-]+$")
            if "id" in app:
                self.assertRegex(app["id"], r"^[A-Za-z0-9_]+(\.[A-Za-z0-9_-]+){2,}$")
            else:
                # Goes into a shortcut: no space, no sign that a command would read.
                self.assertRegex(app["url"], r"^https://[a-z0-9.-]+$")
                self.assertTrue(app["icon"])

    def test_equivalents_are_european_and_offered_only_beside_the_others(self):
        for ask, *equivalent in CATALOG["choices"]:
            european = CATALOG["apps"][ask]["country"] in EUROPE
            self.assertEqual(len(equivalent), 0 if european else 1, ask)
            for name in equivalent:
                self.assertIn(CATALOG["apps"][name]["country"], EUROPE, name)

    def test_every_app_is_offered_once(self):
        offered = [name for choice in CATALOG["choices"] for name in choice]
        self.assertEqual(sorted(offered), sorted(CATALOG["apps"]))

    def test_every_country_has_a_name_in_both_languages(self):
        for country in {app["country"] for app in CATALOG["apps"].values()}:
            self.assertEqual(len(re.findall(rf"\b{country}: \"", TEXTS)), 2, country)


if __name__ == "__main__":
    unittest.main()
