import importlib.machinery
import importlib.util
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

# The tested file is part of the image: nothing must be written next to it.
sys.dont_write_bytecode = True
PATH = Path(__file__).resolve().parent.parent / "image/mkosi.extra/usr/libexec/dionysos/install-system"
loader = importlib.machinery.SourceFileLoader("install_system", str(PATH))
installer = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
loader.exec_module(installer)

DISK = {"path": "/dev/sda", "size": 64 * installer.GIB, "serial": "A1", "beside": False, "whole": True}
ANSWERS = {"user": "zoe", "name": "Zoé", "password": "x", "locale": "fr_FR.UTF-8", "keyboard": "fr",
           "timezone": "Europe/Paris", "mode": "whole", "disk": "/dev/sda", "serial": "A1", "size": DISK["size"]}


OURS = [{"file": f"{n}.conf", "activity": "create", "node": f"/dev/sda{n}"} for n in (4, 3, 2, 1)]
WINDOWS = {"file": None, "activity": "unchanged", "old_size": 5, "raw_size": 5}


class PlanTest(unittest.TestCase):
    def refused(self, plan):
        with self.assertRaises(installer.Refused):
            installer.check_plan(plan)

    def test_new_partitions_beside_untouched_ones(self):
        nodes = [part["node"] for part in installer.check_plan([WINDOWS, *OURS])]
        self.assertEqual(nodes, ["/dev/sda1", "/dev/sda2", "/dev/sda3", "/dev/sda4"])

    def test_reusing_an_existing_partition(self):
        self.refused([WINDOWS, *OURS[:3], {**OURS[3], "activity": "unchanged"}])

    def test_changing_an_existing_partition(self):
        self.refused([{**WINDOWS, "raw_size": 9}, *OURS])
        self.refused([{**WINDOWS, "activity": "resize"}, *OURS])

    def test_missing_partition(self):
        self.refused([WINDOWS, *OURS[:3]])

    def test_only_whole_mode_may_empty_a_disk(self):
        for mode, expected in (("beside", "--empty=refuse"), ("whole", "--empty=force")):
            with mock.patch.object(installer, "read", return_value="[]") as read, \
                    mock.patch.object(installer, "version", return_value="1"), \
                    mock.patch.object(installer, "WORK", Path(self.enterContext(tempfile.TemporaryDirectory()))):
                installer.repart("/dev/sda", mode, dry_run=True)
            self.assertIn(expected, read.call_args.args)
            self.assertIn("--dry-run=yes", read.call_args.args)


def device(path, children=(), **fields):
    return {"path": path, "size": 64 * installer.GIB, "model": "", "serial": "", "type": "disk", "ro": False,
            "partlabel": None, "fstype": None, "pttype": None, "children": list(children), **fields}


STICK = device("/dev/sdb", [device("/dev/sdb2", type="part", partlabel="dionysos-live_1")])


class DisksTest(unittest.TestCase):
    def disks(self, *devices):
        with mock.patch.object(installer, "list_devices", return_value=list(devices)), \
                mock.patch.object(installer, "repart", side_effect=installer.Refused):
            return {disk["path"]: disk for disk in installer.disks()}

    def test_stick_is_never_offered(self):
        self.assertEqual(list(self.disks(STICK, device("/dev/sda"))), ["/dev/sda"])

    def test_nothing_is_offered_when_the_stick_is_not_seen(self):
        with self.assertRaises(installer.Refused):
            self.disks(device("/dev/sda"))

    def test_disk_with_a_table_or_a_file_system_is_not_empty(self):
        for fields in ({"pttype": "dos"}, {"fstype": "ntfs"}):
            with self.subTest(fields):
                self.assertFalse(self.disks(STICK, device("/dev/sda", **fields))["/dev/sda"]["empty"])

    def test_windows_is_recognized(self):
        windows = device("/dev/sda", [device("/dev/sda3", type="part", fstype="BitLocker")], pttype="gpt")
        self.assertTrue(self.disks(STICK, windows)["/dev/sda"]["windows"])


class AnswersTest(unittest.TestCase):
    def check(self, **changes):
        with mock.patch.object(installer, "disks", return_value=[DISK]):
            installer.check_answers({**ANSWERS, **changes})

    def test_valid_answers(self):
        self.check()

    def test_disk_replaced_since_it_was_shown(self):
        with self.assertRaises(installer.Refused):
            self.check(serial="B2")

    def test_mode_that_was_not_offered(self):
        with self.assertRaises(installer.Refused):
            self.check(mode="beside")

    def test_values_that_could_write_elsewhere(self):
        for change in ({"user": "root:x"}, {"timezone": "../../etc/shadow"}, {"locale": "fr\nX=1"},
                       {"password": "a\nroot:b"}, {"name": "a:b"}, {"keyboard": "fr;reboot"}):
            with self.subTest(change), self.assertRaises(installer.Refused):
                self.check(**change)


class AccountTest(unittest.TestCase):
    def test_first_name_already_used_by_the_system(self):
        etc = Path(self.enterContext(tempfile.TemporaryDirectory()))
        (etc / "passwd").write_text("bin:x:2:2::/bin:/usr/sbin/nologin\n")
        (etc / "group").write_text("bin:x:2:\naudio:x:29:\n")
        names = [installer.free_name(user, etc) for user in ("bin", "audio", "zoe")]
        self.assertEqual(names, ["bin-2", "audio-2", "zoe"])


if __name__ == "__main__":
    unittest.main()
