"""The screen of the test VM when it uses the graphics card: QEMU then only shows it through VNC, on a local socket."""
import socket
import struct
import subprocess
import threading
import time
import zlib


class Screen:
    def __init__(self, path):
        self.connection = socket.socket(socket.AF_UNIX)
        self.connection.connect(str(path))
        self.stream = self.connection.makefile("rb")
        self.connection.sendall(self.stream.read(12))  # same version of the protocol
        self.stream.read(self.stream.read(1)[0])
        self.connection.sendall(b"\x01")  # no password
        if struct.unpack(">I", self.stream.read(4))[0]:
            raise ConnectionError("QEMU refused the screen")
        self.connection.sendall(b"\x01")
        width, height, _, name = struct.unpack(">HH16sI", self.stream.read(24))
        self.stream.read(name)
        # 32 bits a pixel, blue first, not compressed; -223 announces a change of size.
        self.connection.sendall(struct.pack(">B3xBBBBHHHBBB3x", 0, 32, 24, 0, 1, 255, 255, 255, 16, 8, 0)
                                + struct.pack(">BxHii", 2, 2, 0, -223))
        self.resize(width, height)

    def resize(self, width, height):
        self.width, self.height = width, height
        self.pixels = bytearray(width * height * 4)

    def update(self, whole=False):
        """Wait for the next change, and apply it to the pixels."""
        self.connection.sendall(struct.pack(">BBHHHH", 3, not whole, 0, 0, self.width, self.height))
        while (kind := self.stream.read(1)) != b"\0":
            if not kind:
                raise EOFError("The VM was shut down")
            if kind == b"\3":
                self.stream.read(struct.unpack(">3xI", self.stream.read(7))[0])
            elif kind != b"\2":
                raise ConnectionError(f"Unknown message from the screen: {kind}")
        for _ in range(struct.unpack(">xH", self.stream.read(3))[0]):
            x, y, width, height, encoding = struct.unpack(">HHHHi", self.stream.read(12))
            if encoding == -223:
                self.resize(width, height)
                continue
            for row in range(y, y + height):
                start = (row * self.width + x) * 4
                self.pixels[start:start + width * 4] = self.stream.read(width * 4)


def shot(path, file):
    screen = Screen(path)
    screen.update(whole=True)
    rows = bytearray()
    for y in range(screen.height):
        line = screen.pixels[y * screen.width * 4:(y + 1) * screen.width * 4]
        colors = bytearray(screen.width * 3)
        colors[0::3], colors[1::3], colors[2::3] = line[2::4], line[1::4], line[0::4]
        rows += b"\0" + colors

    def chunk(kind, content):
        return struct.pack(">I", len(content)) + kind + content + struct.pack(">I", zlib.crc32(kind + content))

    with open(file, "wb") as png:
        png.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", screen.width, screen.height, 8, 2, 0, 0, 0))
                  + chunk(b"IDAT", zlib.compress(bytes(rows), 1)) + chunk(b"IEND", b""))


def film(path, file, during, rate=30):
    """Record the screen while during() runs. Needs ffmpeg."""
    screen = Screen(path)
    screen.update(whole=True)
    size = (screen.width, screen.height)
    done = threading.Event()

    def watch():
        try:
            while not done.is_set():
                screen.update()
        except (EOFError, OSError):
            pass  # The film can go on until the PC is off.

    encoder = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "bgr0", "-s", "%dx%d" % size,
                                "-r", str(rate), "-i", "-", "-c:v", "libx264", "-preset", "ultrafast", "-crf", "16", "-pix_fmt", "yuv420p", file],
                               stdin=subprocess.PIPE)

    def record():
        begin, count = time.monotonic(), 0
        while not done.is_set():
            if (screen.width, screen.height) == size:
                encoder.stdin.write(bytes(screen.pixels))
            count += 1
            time.sleep(max(0, begin + count / rate - time.monotonic()))

    threading.Thread(target=watch, daemon=True).start()
    writer = threading.Thread(target=record)
    writer.start()
    try:
        during()
    finally:
        done.set()
        writer.join()
        encoder.stdin.close()
        encoder.wait()
