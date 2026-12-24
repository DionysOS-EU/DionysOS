#!/usr/bin/env python3
"""The test VM can never reach a real disk. /dev/null plays the real disk here: harmless, and not an ordinary file."""
import argparse
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.dont_write_bytecode = True
import vm

DEVICE = "/dev/null"
POPEN = subprocess.Popen


def make(path, *options):
    subprocess.run(["qemu-img", "create", "-q", "-f", "qcow2", *options, path, "1M"], check=True)


class RealDisksStayOutOfReach(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.folder = Path(temporary.name)
        for name in ("BASE", "DISK", "VARS"):
            self.enterContext(mock.patch.object(vm, name, self.folder / f"{name}.qcow2"))
        self.enterContext(mock.patch.multiple(vm, CACHE=self.folder, PID=self.folder / "pid", SCREEN=self.folder / "screen.sock", BUILD=self.folder / "build"))

    def popen(self, command, **options):
        self.assertFalse(command[0].startswith("qemu-system"), "The VM was started")
        return POPEN(command, **options)

    def refused(self, action, *arguments):
        with self.assertRaisesRegex(SystemExit, "Refused"):
            action(*arguments)

    def test_the_disks_of_this_pc_are_refused(self):
        for block in Path("/sys/class/block").iterdir():
            device = Path("/dev", block.name)
            if device.exists():
                self.refused(vm.ordinary, device)

    def test_installing_on_a_link_to_a_device_is_refused(self):
        vm.BASE.symlink_to(DEVICE)
        self.refused(vm.load, argparse.Namespace(blank=True, image=None))

    def test_starting_on_a_link_to_a_device_is_refused(self):
        make(vm.BASE)
        for file in (vm.DISK, vm.VARS):
            with self.subTest(file.name):
                make(vm.DISK)
                make(vm.VARS)
                file.unlink()
                file.symlink_to(DEVICE)
                with mock.patch.object(vm.subprocess, "Popen", self.popen):
                    self.refused(vm.start, argparse.Namespace(gui=False, gpu=False, usb=False))
                file.unlink()

    def test_a_virtual_disk_based_on_a_device_is_refused(self):
        make(vm.DISK, "-u", "-b", DEVICE, "-F", "raw")
        self.refused(vm.drive, "format=qcow2", vm.DISK)

    def test_a_comma_in_a_name_adds_no_option(self):
        self.assertEqual(vm.drive("format=raw", "/a,file=/dev/sda"), ["-drive", "format=raw,file=/a,,file=/dev/sda"])

    def test_root_is_refused(self):
        with mock.patch.object(vm.os, "geteuid", return_value=0), mock.patch.object(sys, "argv", ["vm.py", "load", "--blank"]):
            with self.assertRaisesRegex(SystemExit, "root"):
                vm.main()

    def test_the_installer_comes_from_the_checked_version(self):
        out = vm.BUILD / "out"
        out.mkdir(parents=True)
        for version in (60, 61):
            (out / f"dionysos-usb_{version}.img").touch()
        (vm.BUILD / "ready").write_text("60\n")
        self.assertEqual(vm.ready("dionysos-usb_{}.img").name, "dionysos-usb_60.img")


if __name__ == "__main__":
    unittest.main()
