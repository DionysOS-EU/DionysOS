import tempfile
import unittest
from pathlib import Path
from unittest import mock

import build


class PublishTest(unittest.TestCase):
    def listed(self, folder_name):
        with tempfile.TemporaryDirectory() as root:
            out, folder = Path(root, "out"), Path(root, folder_name)
            out.mkdir()
            folder.mkdir()
            (folder / "dionysos_1.efi").write_text("test image with a public password")
            (out / "dionysos_2.root.raw").write_text("system")
            (out / "dionysos_2.efi").write_text("start file")
            with mock.patch.object(build, "BUILD", Path(root)):
                build.publish("2", ["true"], folder)
            return [line.split()[1] for line in (folder / "SHA256SUMS").read_text().splitlines()]

    def test_release_signs_only_its_own_version(self):
        self.assertEqual(self.listed("release"), ["dionysos_2.efi", "dionysos_2.root.xz"])

    def test_updates_keep_earlier_test_versions(self):
        self.assertIn("dionysos_1.efi", self.listed("updates"))

    def test_no_release_without_an_update_server(self):
        with tempfile.TemporaryDirectory() as root, mock.patch.object(build, "REPO", Path(root)):
            with self.assertRaisesRegex(SystemExit, "update server"):
                build.signing_key(testing=False)


if __name__ == "__main__":
    unittest.main()
