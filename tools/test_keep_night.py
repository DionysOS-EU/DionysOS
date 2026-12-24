import importlib.machinery
import importlib.util
import sys
import unittest
from pathlib import Path

# The tested file is part of the image: nothing must be written next to it.
sys.dont_write_bytecode = True
PATH = Path(__file__).resolve().parent.parent / "image/mkosi.extra/usr/libexec/dionysos/keep-night"
loader = importlib.machinery.SourceFileLoader("keep_night", str(PATH))
night = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
loader.exec_module(night)

PICTURE = b"P6\n2 2\n255\n" + bytes(range(1, 13))


class PixelsTest(unittest.TestCase):
    def test_colors_and_padding_of_the_screen(self):
        self.assertEqual(night.pixels(PICTURE, 2, 2, 10),
                         bytes([3, 2, 1, 0, 6, 5, 4, 0, 0, 0, 9, 8, 7, 0, 12, 11, 10, 0, 0, 0]))

    def test_picture_that_does_not_fit_is_refused(self):
        for picture in (PICTURE[:-1], PICTURE + b"x", b"", PICTURE.replace(b"2 2", b"4 1")):
            with self.subTest(picture):
                self.assertIsNone(night.pixels(picture, 2, 2, 8))


if __name__ == "__main__":
    unittest.main()
