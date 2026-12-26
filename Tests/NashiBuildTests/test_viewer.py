# SPDX-License-Identifier: Apache-2.0
"""`nashi view`: what nashi-viewer-gtk does apart from its window, headlessly, and its window under
a virtual display where GTK 4 and Xvfb are there.

docs/spec/NashiHost/SessionRequests.md, "Live stream" and "Viewer".
"""
import contextlib
import ctypes
import ctypes.util
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import re
import select
import shutil
import signal
import socket
import struct
import subprocess
import sys
import tempfile
import threading
import time
import unittest

from test_live_session import MANIFEST, UIKIT_APP

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
NASHI = REPOSITORY / "nashi"
SOURCES = REPOSITORY / "viewer-gtk"
HANG_LIMIT = 300
sys.path.insert(0, str(REPOSITORY))
import nashi_viewer  # noqa: E402


def load_nashi():
    loader = importlib.machinery.SourceFileLoader("nashi_launcher", str(NASHI))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module


class Picture(ctypes.Structure):
    _fields_ = [("width", ctypes.c_uint32), ("height", ctypes.c_uint32), ("scale", ctypes.c_uint32),
                ("x", ctypes.c_double), ("y", ctypes.c_double)]


class Stream(ctypes.Structure):
    _fields_ = [("bytes", ctypes.c_void_p), ("count", ctypes.c_size_t), ("capacity", ctypes.c_size_t),
                ("used", ctypes.c_size_t)]


class Message(ctypes.Structure):
    _fields_ = [("picture", Picture), ("data", ctypes.c_void_p), ("length", ctypes.c_size_t)]


class Drag(ctypes.Structure):
    _fields_ = [("down", ctypes.c_int), ("x", ctypes.c_double), ("y", ctypes.c_double)]


def compile_core(directory):
    """core.c, which needs no GTK, as a library of its own."""
    compiler = shutil.which(os.environ.get("CC") or "cc")
    if compiler is None:
        raise unittest.SkipTest("no C compiler")
    library = Path(directory) / "core.so"
    subprocess.run([compiler, "-Wall", "-Wextra", "-Werror", "-shared", "-fPIC", "-o", library, SOURCES / "core.c",
                    "-lm"], check=True, timeout=HANG_LIMIT)
    core = ctypes.CDLL(str(library))
    double, size, text = ctypes.c_double, ctypes.c_size_t, ctypes.c_char_p
    buffer = ctypes.POINTER(ctypes.c_uint8)
    core.viewer_point.argtypes = [ctypes.POINTER(Picture), *[double] * 4, *[ctypes.POINTER(double)] * 2]
    core.viewer_next.argtypes = [ctypes.POINTER(Stream), ctypes.POINTER(Message)]
    core.viewer_append.argtypes = [ctypes.POINTER(Stream), text, size]
    core.viewer_free.argtypes = [ctypes.POINTER(Stream)]
    for name in ("viewer_press", "viewer_drag_to"):
        function = getattr(core, name)
        function.argtypes = [ctypes.POINTER(Drag), ctypes.POINTER(Picture), *[double] * 5, buffer]
        function.restype = size
    core.viewer_release.argtypes = [ctypes.POINTER(Drag), ctypes.c_int, double, buffer]
    core.viewer_release.restype = size
    core.viewer_key_message.argtypes = [buffer, ctypes.c_int, text, size]
    core.viewer_key_message.restype = size
    core.viewer_text_chunk.argtypes = [text, size]
    core.viewer_text_chunk.restype = size
    core.viewer_special_key.argtypes = [ctypes.c_uint]
    core.viewer_special_key.restype = text
    core.viewer_connect.argtypes = [text, text, size]
    core.viewer_request.argtypes = [text, ctypes.c_int, text, text, size]
    return core


def read_messages(core, stream):
    found = []
    message = Message()
    while (kind := core.viewer_next(stream, message)) != 0:
        if kind < 0:
            return found + [("broken",)]
        data = ctypes.string_at(message.data, message.length)
        if kind == 1:
            picture = message.picture
            found.append(("picture", picture.width, picture.height, picture.scale, picture.x, picture.y, data))
        else:
            found.append(("diagnostic", data))
    return found


def picture_bytes(width, height, scale=1, x=0.0, y=0.0):
    return struct.pack(">BIIIdd", 1, width, height, scale, x, y) + bytes(range(width * height * 4))


class ViewerCoreTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-viewer-core-")
        cls.addClassCleanup(scratch.cleanup)
        cls.core = compile_core(scratch.name)

    def parse(self, data, piece):
        stream = Stream()
        self.addCleanup(self.core.viewer_free, stream)
        found = []
        for start in range(0, len(data), piece):
            part = data[start:start + piece]
            self.assertEqual(self.core.viewer_append(stream, part, len(part)), 0)
            found += read_messages(self.core, stream)
        return found

    def test_the_stream_is_read_in_any_pieces(self):
        data = picture_bytes(2, 1, 3, 4.0, -5.0) + picture_bytes(1, 2) + struct.pack(">BI", 2, 3) + b"bad"
        expected = [("picture", 2, 1, 3, 4.0, -5.0, bytes(range(8))), ("picture", 1, 2, 1, 0.0, 0.0, bytes(range(8))),
                    ("diagnostic", b"bad")]
        for piece in (1, 7, len(data)):
            self.assertEqual(self.parse(data, piece), expected)

    def test_a_refusal_and_what_is_no_message(self):
        refusal = struct.pack(">BQ", 1, 2) + b"no"
        self.assertEqual(self.parse(refusal, 3), [("diagnostic", b"no")])
        for data in (struct.pack(">BIIIdd", 1, 100000, 1, 1, 0, 0), struct.pack(">BIIIdd", 1, 1, 0, 1, 0, 0),
                     struct.pack(">BIIIdd", 1, 1, 1, 0, 0, 0), struct.pack(">BIIIdd", 1, 1, 1, 1, float("nan"), 0),
                     b"\x07\0\0\0\0", struct.pack(">BI", 2, 1 << 30)):
            self.assertEqual(self.parse(data, len(data)), [("broken",)], data)

    def point(self, picture, *view_and_place):
        x, y = ctypes.c_double(), ctypes.c_double()
        inside = self.core.viewer_point(picture, *view_and_place, x, y)
        return inside, x.value, y.value

    def test_places_of_the_window_are_points_of_the_screen(self):
        picture = Picture(1206, 2622, 3, 0, 0)
        self.assertEqual(self.point(picture, 402, 874, 100, 550), (1, 100.0, 550.0))
        # A wider view centers the picture, and half its size halves it.
        self.assertEqual(self.point(picture, 301, 437, 100, 100), (1, 100.0, 200.0))
        self.assertEqual(self.point(picture, 301, 437, 49, 0)[0], 0)
        self.assertEqual(self.point(picture, 402, 974, 0, 50), (1, 0.0, 0.0))
        self.assertEqual(self.point(picture, 402, 874, 402, 10)[0], 0)
        self.assertEqual(self.point(Picture(300, 600, 3, 20, 40), 100, 200, 10, 20), (1, 30.0, 60.0))
        self.assertEqual(self.point(picture, 402, 874, 1e300, 0)[:2], (0, 1e6))
        for bad in ((0, 874, 1, 1), (402, -1, 1, 1), (402, 874, float("nan"), 1), (float("inf"), 874, 1, 1)):
            self.assertEqual(self.point(picture, *bad)[0], -1, bad)
        self.assertEqual(self.point(Picture(), 402, 874, 1, 1)[0], -1)

    def test_the_mouse_is_one_finger(self):
        picture, drag = Picture(804, 1748, 2, 0, 0), Drag()
        out = (ctypes.c_uint8 * 27)()

        def sent(function, *arguments):
            count = getattr(self.core, function)(drag, *arguments, out)
            return struct.unpack(">BBBddd", bytes(out)) if count == 27 else count

        view = (picture, 402, 874)
        self.assertEqual(sent("viewer_drag_to", *view, 10, 10, 1.0), 0)
        self.assertEqual(sent("viewer_release", 0, 1.0), 0)
        self.assertEqual(sent("viewer_press", *view, 500, 10, 1.0), 0)
        self.assertEqual(sent("viewer_press", *view, 10, 20, 1.5), (4, 1, 0, 10.0, 20.0, 1.5))
        self.assertEqual(sent("viewer_press", *view, 11, 20, 1.6), 0)
        self.assertEqual(sent("viewer_drag_to", *view, 10, 20, 1.6), 0)
        self.assertEqual(sent("viewer_drag_to", *view, 500, 30, 1.75), (4, 2, 0, 500.0, 30.0, 1.75))
        self.assertEqual(sent("viewer_release", 0, 2.0), (4, 3, 0, 500.0, 30.0, 2.0))
        sent("viewer_press", *view, 1, 2, 3.0)
        self.assertEqual(sent("viewer_release", 1, 4.0), (4, 4, 0, 1.0, 2.0, 4.0))

    def test_keys(self):
        for keysym, text in ((0xff08, b"\b"), (0xff0d, b"\n"), (0xff8d, b"\n"), (0xff09, b"\t"), (ord("a"), None),
                             (0xff1b, None)):
            self.assertEqual(self.core.viewer_special_key(keysym), text, hex(keysym))
        out = (ctypes.c_uint8 * 1028)()
        count = self.core.viewer_key_message(out, 1, "é".encode(), 2)
        self.assertEqual(bytes(out[:count]), b"\x03\x01\x00\x02\xc3\xa9")
        for length in (0, 1025):
            self.assertEqual(self.core.viewer_key_message(out, 1, b"a" * length, length), 0, length)
        long = ("a" + "é" * 600).encode()
        self.assertEqual(self.core.viewer_text_chunk(long, len(long)), 1023)
        self.assertEqual(self.core.viewer_text_chunk(b"abc", 3), 3)

    def test_control_requests(self):
        with tempfile.TemporaryDirectory(prefix="nashi-viewer-control-") as scratch:
            server = socket.socket(socket.AF_UNIX)
            self.addCleanup(server.close)
            server.bind(str(Path(scratch) / "requests.sock"))
            server.listen()
            server.settimeout(HANG_LIMIT)
            seen = []
            answers = [struct.pack(">BQ", 0, 0), struct.pack(">BQ", 1, 4) + b"nope"]

            def serve():
                for answer in answers:
                    connection = server.accept()[0]
                    with connection:
                        seen.append(connection.recv(100))
                        connection.sendall(answer)

            thread = threading.Thread(target=serve)
            thread.start()
            diagnostic = ctypes.create_string_buffer(256)
            directory = os.fsencode(scratch)
            self.assertEqual(self.core.viewer_request(directory, 16, None, diagnostic, 256), 0)
            self.assertEqual(self.core.viewer_request(directory, 20, b"mode manual", diagnostic, 256), -1)
            thread.join(HANG_LIMIT)
            self.assertEqual(diagnostic.value, b"nope")
            self.assertEqual(seen, [b"\x10", b"\x14\x00\x00\x00\x0bmode manual"])
            self.assertEqual(self.core.viewer_request(os.fsencode(scratch + "/none"), 16, None, diagnostic, 256), -1)


class ViewerWithoutGTKTests(unittest.TestCase):
    def test_view_and_run_window_exit_with_2_and_say_what_to_install(self):
        with tempfile.TemporaryDirectory(prefix="nashi-viewer-nogtk-") as scratch:
            empty = Path(scratch) / "empty"
            empty.mkdir()
            no_gtk = dict(os.environ, PKG_CONFIG_LIBDIR=str(empty), PKG_CONFIG_PATH="")
            no_tool = dict(os.environ, PATH=str(empty))
            for environment, said in ((no_gtk, "does not find"), (no_tool, "is not installed")):
                for arguments in (["view"], ["view", "0" * 32], ["run", "--window"]):
                    result = subprocess.run([sys.executable, NASHI, *arguments], cwd=scratch, env=environment,
                                            capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertEqual(result.returncode, 2, result.stderr)
                    self.assertIn(said, result.stderr)
                    self.assertIn("apt install libgtk-4-dev", result.stderr)
                    self.assertFalse((Path(scratch) / ".nashi").exists())


def gtk_missing():
    try:
        nashi_viewer.pkg_config("--cflags")
    except nashi_viewer.Unavailable as error:
        return str(error)
    return None


class XImage(ctypes.Structure):
    _fields_ = [("width", ctypes.c_int), ("height", ctypes.c_int), ("xoffset", ctypes.c_int),
                ("format", ctypes.c_int), ("data", ctypes.c_void_p), ("byte_order", ctypes.c_int),
                ("bitmap_unit", ctypes.c_int), ("bitmap_bit_order", ctypes.c_int), ("bitmap_pad", ctypes.c_int),
                ("depth", ctypes.c_int), ("bytes_per_line", ctypes.c_int), ("bits_per_pixel", ctypes.c_int)]


class Display:
    """An X server of its own, with what a hand does at it (XTEST) and what an eye sees."""
    SIZE = (1280, 1400)

    def __init__(self, test):
        server, x11, xtst = shutil.which("Xvfb"), ctypes.util.find_library("X11"), ctypes.util.find_library("Xtst")
        if not (server and x11 and xtst):
            test.skipTest("no virtual display: Xvfb, libX11 and libXtst are needed")
        readable, writable = os.pipe()
        process = subprocess.Popen([server, "-displayfd", str(writable), "-screen", "0", "%dx%dx24" % self.SIZE,
                                    "-nolisten", "tcp"], pass_fds=[writable], stdout=subprocess.DEVNULL,
                                   stderr=subprocess.DEVNULL)
        test.addCleanup(process.wait)
        test.addCleanup(process.terminate)
        os.close(writable)
        with os.fdopen(readable) as pipe:
            test.assertTrue(select.select([pipe], [], [], HANG_LIMIT)[0], "Xvfb did not start")
            self.name = ":" + pipe.readline().strip()
        self.x, self.test_library = ctypes.CDLL(x11), ctypes.CDLL(xtst)
        self.x.XOpenDisplay.restype = ctypes.c_void_p
        self.x.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
        self.x.XDefaultRootWindow.restype = ctypes.c_ulong
        self.x.XGetImage.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int, ctypes.c_int, ctypes.c_uint,
                                     ctypes.c_uint, ctypes.c_ulong, ctypes.c_int]
        self.x.XGetImage.restype = ctypes.POINTER(XImage)
        self.x.XDestroyImage = None
        self.x.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
        self.x.XKeysymToKeycode.restype = ctypes.c_uint
        self.x.XSync.argtypes = [ctypes.c_void_p, ctypes.c_int]
        self.x.XFree.argtypes = [ctypes.c_void_p]
        for name, arguments in (("XTestFakeMotionEvent", [ctypes.c_int] * 3), ("XTestFakeButtonEvent", [ctypes.c_uint, ctypes.c_int]),
                                ("XTestFakeKeyEvent", [ctypes.c_uint, ctypes.c_int])):
            getattr(self.test_library, name).argtypes = [ctypes.c_void_p, *arguments, ctypes.c_ulong]
        self.display = self.x.XOpenDisplay(self.name.encode())
        test.assertTrue(self.display, "the display does not open")
        self.x.XCloseDisplay.argtypes = [ctypes.c_void_p]
        test.addCleanup(self.x.XCloseDisplay, self.display)

    def red_box(self):
        """Left, top and width of the pure red on the screen, or None."""
        image = self.x.XGetImage(self.display, self.x.XDefaultRootWindow(self.display), 0, 0, *self.SIZE,
                                 0xFFFFFFFF, 2)
        stride = image.contents.bytes_per_line
        data = ctypes.string_at(image.contents.data, stride * self.SIZE[1])
        self.x.XFree(image.contents.data)
        self.x.XFree(image)
        for row in range(self.SIZE[1]):
            line = data[row * stride:(row + 1) * stride]
            for red in re.finditer(rb"(?:\0\0\xff.){101,}", line, re.DOTALL):
                if red.start() % 4 == 0:
                    return red.start() // 4, row, len(red.group()) // 4
        return None

    def done(self):
        self.x.XSync(self.display, 0)
        time.sleep(0.2)

    def click(self, x, y):
        self.test_library.XTestFakeMotionEvent(self.display, -1, round(x), round(y), 0)
        self.done()
        for down in (1, 0):
            self.test_library.XTestFakeButtonEvent(self.display, 1, down, 0)
            self.done()

    def key(self, *keysyms):
        codes = [self.x.XKeysymToKeycode(self.display, keysym) for keysym in keysyms]
        for down, order in ((1, codes), (0, codes[::-1])):
            for code in order:
                self.test_library.XTestFakeKeyEvent(self.display, code, down, 0)
        self.done()


def kill_app(pid):
    """Kills a session's app, which may have ended and been reaped: its launcher has exited."""
    with contextlib.suppress(ProcessLookupError):
        os.kill(pid, signal.SIGKILL)


class ViewerSessionTests(unittest.TestCase):
    """One running app, and a session of it for each test."""

    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-viewer-")
        cls.addClassCleanup(scratch.cleanup)
        cls.package = Path(scratch.name) / "Minimal App"
        shutil.copytree(HERE / "MinimalApp", cls.package)
        (cls.package / "Package.swift").write_text(MANIFEST)
        (cls.package / "Sources/MinimalApp/main.swift").write_text(UIKIT_APP)
        cls.core = compile_core(scratch.name)
        cls.nashi = load_nashi()
        cls.command("build")

    @classmethod
    def command(cls, *arguments, environment=None):
        result = subprocess.run([NASHI, *arguments, "--json"], cwd=cls.package, env=environment,
                                capture_output=True, text=True, timeout=HANG_LIMIT)
        if result.returncode != 0:
            raise AssertionError(f"nashi {' '.join(arguments)}: {result.returncode}: {result.stderr}")
        return json.loads(result.stdout)

    def setUp(self):
        session = self.command("run")["session"]
        self.directory = self.package / ".nashi/sessions" / session
        self.addCleanup(kill_app, int((self.directory / "pid").read_text()))
        self.command("tree")

    def mode(self):
        return self.command("clock")["mode"]

    def log(self, start):
        """The first line the app logs that starts with `start`."""
        deadline = time.monotonic() + HANG_LIMIT
        while True:
            lines = (self.directory / "output.log").read_text().splitlines()
            if found := [line for line in lines if line.startswith(start)]:
                return found[0]
            self.assertLess(time.monotonic(), deadline, lines)
            time.sleep(0.05)

    def test_the_protocol_reaches_the_app(self):
        diagnostic = ctypes.create_string_buffer(256)
        descriptor = self.core.viewer_connect(os.fsencode(self.directory), diagnostic, 256)
        self.assertGreaterEqual(descriptor, 0, diagnostic.value)
        stream = Stream()
        self.addCleanup(self.core.viewer_free, stream)
        with socket.socket(fileno=descriptor) as live:
            live.settimeout(HANG_LIMIT)
            live.sendall(b"\x0e")
            found = []
            while not found:
                data = live.recv(1 << 20)
                self.assertTrue(data, "the stream ended")
                self.core.viewer_append(stream, data, len(data))
                found = read_messages(self.core, stream)
            self.assertEqual(found[0][:6], ("picture", 1206, 2622, 3, 0.0, 0.0))
            picture, drag, out = Picture(1206, 2622, 3, 0, 0), Drag(), (ctypes.c_uint8 * 27)()
            self.assertEqual(self.core.viewer_press(drag, picture, 201, 437, 50, 275, 1.0, out), 27)
            live.sendall(bytes(out))
            self.assertEqual(self.core.viewer_release(drag, 0, 1.1, out), 27)
            live.sendall(bytes(out))
            self.assertTrue(self.log("pad ended").startswith("pad ended 100,550"))

    def test_the_clock_is_real_while_attached(self):
        attached = nashi_viewer.attached_clock
        self.assertEqual(self.mode(), "settled")
        with attached(self.nashi, self.directory):
            with attached(self.nashi, self.directory):
                self.assertEqual(self.mode(), "realtime")
            # The other window is still attached; a toolbar's change does not outlast the windows.
            self.assertEqual(self.mode(), "realtime")
        self.assertEqual(self.mode(), "settled")
        # A mode asked for while attached stays.
        with attached(self.nashi, self.directory):
            self.command("clock", "mode", "manual")
        self.assertEqual(self.mode(), "manual")
        # One asked for before is followed.
        with attached(self.nashi, self.directory):
            self.assertEqual(self.mode(), "manual")
        self.assertEqual(self.mode(), "manual")

    def start_viewer(self, environment):
        viewer = subprocess.Popen([NASHI, "view", "--report-ready"], cwd=self.package, env=environment,
                                  stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
                                  start_new_session=True)
        self.addCleanup(viewer.stderr.close)
        self.addCleanup(viewer.stdout.close)
        self.addCleanup(lambda: viewer.poll() is None and os.killpg(viewer.pid, signal.SIGKILL))
        return viewer

    def test_the_window_under_a_virtual_display(self):
        if reason := gtk_missing():
            self.skipTest(reason)
        display = Display(self)
        environment = dict(os.environ, DISPLAY=display.name, GDK_BACKEND="x11", GSK_RENDERER="cairo",
                           GTK_A11Y="none", GTK_IM_MODULE="gtk-im-context-simple")
        environment.pop("WAYLAND_DISPLAY", None)
        viewer = self.start_viewer(environment)
        self.assertTrue(select.select([viewer.stdout], [], [], HANG_LIMIT)[0], "no window")
        self.assertEqual(viewer.stdout.readline(), "ready\n", viewer.poll())
        deadline = time.monotonic() + HANG_LIMIT
        while (box := display.red_box()) is None:
            self.assertLess(time.monotonic(), deadline, "the app's picture does not show")
            time.sleep(0.2)
        time.sleep(1)
        left, top, width = display.red_box()
        scale = width / 402

        def click(x, y):
            display.click(left + x * scale, top + (y - 500) * scale)

        self.assertEqual(self.mode(), "realtime")
        click(100, 550)
        x, y = map(int, self.log("pad began").split()[2].split(","))
        self.assertAlmostEqual(x, 100, delta=2)
        self.assertAlmostEqual(y, 550, delta=2)
        click(110, 460)
        time.sleep(1)
        display.key(ord("h"))
        self.assertEqual(self.log("insert"), "insert h gives h")
        display.key(0xff08)
        self.assertEqual(self.log("delete"), "delete gives ")
        display.key(0xffe9, ord("m"))  # Alt+M, the toolbar's Manual
        deadline = time.monotonic() + HANG_LIMIT
        while self.mode() != "manual":
            self.assertLess(time.monotonic(), deadline, "the toolbar did not change the clock")
        display.key(0xffe3, ord("w"))
        self.assertEqual(viewer.wait(HANG_LIMIT), 0, viewer.stderr.read())
        self.assertEqual(self.mode(), "settled")

    def test_run_window_returns_and_the_window_ends_with_the_app(self):
        if reason := gtk_missing():
            self.skipTest(reason)
        display = Display(self)
        environment = dict(os.environ, DISPLAY=display.name, GDK_BACKEND="x11", GSK_RENDERER="cairo",
                           GTK_A11Y="none")
        environment.pop("WAYLAND_DISPLAY", None)
        session = self.command("run", "--window", environment=environment)["session"]
        directory = self.package / ".nashi/sessions" / session
        pid = int((directory / "pid").read_text())
        self.addCleanup(kill_app, pid)
        self.assertEqual(self.command("clock", "--session", session)["mode"], "realtime")
        self.command("lifecycle", "terminate", "--session", session)
        deadline = time.monotonic() + HANG_LIMIT
        while (directory / "viewer.clock").exists():
            self.assertLess(time.monotonic(), deadline, (directory / "viewer.log").read_text())
            time.sleep(0.1)
        self.assertIn("the session ended", (directory / "viewer.log").read_text())

    def test_without_a_display_the_clock_is_put_back(self):
        if reason := gtk_missing():
            self.skipTest(reason)
        environment = {key: value for key, value in os.environ.items() if key not in ("DISPLAY", "WAYLAND_DISPLAY")}
        viewer = self.start_viewer(environment)
        self.assertEqual(viewer.wait(HANG_LIMIT), 1)
        self.assertIn("no display", viewer.stderr.read())
        self.assertEqual(self.mode(), "settled")


if __name__ == "__main__":
    unittest.main()
