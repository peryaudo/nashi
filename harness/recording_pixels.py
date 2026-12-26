# SPDX-License-Identifier: Apache-2.0
"""Numbers from the simulator's whole-screen picture (harness/app-recordings.md, "Measurements").

The picture is read from the bucket into a directory outside every worktree, which is removed when
the measuring ends. Only the numbers leave this module.
"""
import json
import math
import os
import re
import signal
import struct
import subprocess
import tempfile
import zlib
from contextlib import contextmanager
from pathlib import Path

# Points to pixels of the pinned device (oracle/ORACLE_ENV.json, iPhone 17).
SCALE = 3
MAX_RECTANGLES = 60
MAX_LINES = 40
MAX_LINE_PIXELS = 128
MAX_PICTURE = 32 * 1024 * 1024
MAX_SIDE = 8192
VERSION = 1
SIGNATURE = b"\x89PNG\r\n\x1a\n"


class Unmeasurable(Exception):
    """A request or picture that cannot be measured; the message holds no picture or path."""


class Gone(Unmeasurable):
    """The bucket no longer has the picture."""


def number(value):
    return type(value) in (int, float) and math.isfinite(value) and 0 <= value <= MAX_SIDE


def check_requests(measurements, steps):
    """Refuses a list of measurements that is not well formed, names another step, or is too large.
    `steps` are the ids of the scenario's steps that are recorded."""
    if not isinstance(measurements, list) or not measurements:
        raise Unmeasurable("measurements must be a nonempty list")
    rectangles = lines = 0
    for index, entry in enumerate(measurements):
        where = f"measurement {index}"
        if not isinstance(entry, dict) or not isinstance(entry.get("step"), str):
            raise Unmeasurable(f"{where} must be an object with a step")
        if entry["step"] not in steps:
            raise Unmeasurable(f"{where}: unknown step {json.dumps(entry['step'])}")
        if set(entry) == {"step", "rect"}:
            rect = entry["rect"]
            if not (isinstance(rect, list) and len(rect) == 4 and all(map(number, rect))
                    and rect[2] > 0 and rect[3] > 0):
                raise Unmeasurable(f"{where}: rect is [x, y, width, height] in points, finite, not negative "
                                   "and of a size above 0")
            rectangles += 1
        elif set(entry) == {"step", "line", "at", "pixels"}:
            at, count = entry["at"], entry["pixels"]
            if entry["line"] not in ("horizontal", "vertical"):
                raise Unmeasurable(f"{where}: line is horizontal or vertical")
            if not (isinstance(at, list) and len(at) == 2 and all(map(number, at))):
                raise Unmeasurable(f"{where}: at is [x, y] in points, finite and not negative")
            if type(count) is not int or not 1 <= count <= MAX_LINE_PIXELS:
                raise Unmeasurable(f"{where}: pixels is an integer from 1 to {MAX_LINE_PIXELS}")
            lines += 1
        else:
            raise Unmeasurable(f"{where} is {{step, rect}} or {{step, line, at, pixels}}")
    if rectangles > MAX_RECTANGLES or lines > MAX_LINES:
        raise Unmeasurable(f"a request takes at most {MAX_RECTANGLES} rectangles and {MAX_LINES} lines")


class Picture:
    """A PNG of 8 or 16 bits, RGB or RGBA, not interlaced, decoded up to the rows that are asked for."""

    def __init__(self, data):
        if not data.startswith(SIGNATURE):
            raise Unmeasurable("the picture is not a PNG")
        offset, header, compressed, profile = len(SIGNATURE), None, [], None
        ended = False
        while offset + 12 <= len(data) and not ended:
            length, kind = struct.unpack_from(">I4s", data, offset)
            body = data[offset + 8:offset + 8 + length]
            if len(body) != length or offset + 12 + length > len(data):
                break
            if struct.unpack_from(">I", data, offset + 8 + length)[0] != zlib.crc32(kind + body):
                raise Unmeasurable("the picture is damaged")
            if kind == b"IHDR" and length == 13:
                header = struct.unpack(">IIBBBBB", body)
            elif kind == b"IDAT":
                compressed.append(body)
            elif kind == b"sRGB":
                profile = "sRGB"
            elif kind == b"iCCP":
                profile = body.split(b"\0", 1)[0].decode("latin-1")
            elif kind == b"IEND":
                ended = True
            offset += 12 + length
        if not ended or header is None:
            raise Unmeasurable("the picture is cut off")
        self.width, self.height, self.depth, color, compression, filtering, interlace = header
        if (self.depth not in (8, 16) or color not in (2, 6) or compression or filtering or interlace
                or not 0 < self.width <= MAX_SIDE or not 0 < self.height <= MAX_SIDE):
            raise Unmeasurable("the picture is of a kind that cannot be read")
        self.profile = profile
        self.channels = 3 if color == 2 else 4
        self.step = self.channels * self.depth // 8
        self.stride = self.width * self.step
        self.compressed = b"".join(compressed)
        self.rows = []
        self.inflater = zlib.decompressobj()
        self.pending = bytearray()

    def row(self, y):
        while len(self.rows) <= y:
            need = self.stride + 1 - len(self.pending)
            try:
                more = self.inflater.decompress(self.compressed, need)
            except zlib.error:
                raise Unmeasurable("the picture is damaged") from None
            self.compressed = self.inflater.unconsumed_tail
            self.pending += more
            if len(self.pending) < self.stride + 1:
                if not more:
                    raise Unmeasurable("the picture is cut off")
                continue
            previous = self.rows[-1] if self.rows else bytes(self.stride)
            self.rows.append(unfilter(self.pending[0], self.pending[1:], previous, self.step))
            self.pending = bytearray()
        return self.rows[y]

    def pixel(self, x, y):
        """[red, green, blue] as 8-bit values."""
        row, at = self.row(y), x * self.step
        if self.depth == 8:
            return list(row[at:at + 3])
        return [((row[at + 2 * c] << 8 | row[at + 2 * c + 1]) * 255 + 32767) // 65535 for c in range(3)]


def unfilter(kind, line, previous, step):
    """One row of a PNG without its filter (https://www.w3.org/TR/png-3/#9Filters)."""
    if kind == 0:
        return bytes(line)
    if kind == 2:
        return bytes((a + b) & 255 for a, b in zip(line, previous))
    if kind not in (1, 3, 4):
        raise Unmeasurable("the picture is damaged")
    # Each byte of a pixel is a sequence of its own; a whole screen goes through these loops.
    out = bytearray(len(line))
    for lane in range(step):
        done, a, c = [], 0, 0
        for x, b in zip(line[lane::step], previous[lane::step]):
            if kind == 1:
                a = (x + a) & 255
            elif kind == 3:
                a = (x + (a + b) // 2) & 255
            elif b == c:
                a = (x + a) & 255
            else:
                pa, pb = b - c, a - c
                pc = abs(pa + pb)
                pa, pb = abs(pa), abs(pb)
                a = (x + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
            c = b
            done.append(a)
        out[lane::step] = bytes(done)
    return bytes(out)


def pixels_from(point):
    """The pixel edge of a coordinate in points, rounded half up."""
    return math.floor(point * SCALE + 0.5)


def luminance(rgb):
    """Rec. 709 weights of the encoded values, in ten thousandths so that ties are exact."""
    return 2126 * rgb[0] + 7152 * rgb[1] + 722 * rgb[2]


def bounds(entry, width, height):
    """(x0, y0, x1, y1) in pixels, refused when it leaves the screen."""
    if "rect" in entry:
        x, y, w, h = entry["rect"]
        box = pixels_from(x), pixels_from(y), pixels_from(x + w), pixels_from(y + h)
        if box[2] <= box[0] or box[3] <= box[1]:
            raise Unmeasurable(f"the rectangle {entry['rect']} holds no pixel")
    else:
        x, y = map(pixels_from, entry["at"])
        count = entry["pixels"]
        box = (x, y, x + count, y + 1) if entry["line"] == "horizontal" else (x, y, x + 1, y + count)
    if box[2] > width or box[3] > height:
        raise Unmeasurable(f"step {entry['step']}: {json.dumps(entry)} leaves the screen of "
                           f"{width / SCALE:g} by {height / SCALE:g} points")
    return box


def measure(picture, entry):
    """One measurement of one picture, with the step, request, scale and size beside it."""
    x0, y0, x1, y1 = bounds(entry, picture.width, picture.height)
    result = {"step": entry["step"], "request": entry, "scale": SCALE,
              "size": [picture.width, picture.height], "profile": picture.profile}
    if "rect" in entry:
        total, darkest, lightest = [0, 0, 0], None, None
        for y in range(y0, y1):
            for x in range(x0, x1):
                rgb = picture.pixel(x, y)
                total = [t + v for t, v in zip(total, rgb)]
                if darkest is None or luminance(rgb) < luminance(darkest):
                    darkest = rgb
                if lightest is None or luminance(rgb) > luminance(lightest):
                    lightest = rgb
        count = (x1 - x0) * (y1 - y0)
        result.update(pixels=count, mean=[round(t / count, 2) for t in total], darkest=darkest, lightest=lightest)
    else:
        result["values"] = [picture.pixel(x, y) for y in range(y0, y1) for x in range(x0, x1)]
    return result


@contextmanager
def removed_on_signals():
    """A signal that would end the process raises instead, so that the copy is removed."""
    def end(signum, frame):
        raise SystemExit(128 + signum)

    before = {s: signal.signal(s, end) for s in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP)}
    try:
        yield
    finally:
        for s, handler in before.items():
            signal.signal(s, handler)


def bucket(arguments):
    """tools/r2 of the checkout with the credentials of harness/env.sh."""
    try:
        done = subprocess.run(["bash", "-c", '. harness/env.sh && exec "$@"', "recording-pixels", "tools/r2",
                               *arguments], stdin=subprocess.DEVNULL, capture_output=True, timeout=600)
    except subprocess.TimeoutExpired:
        raise Unmeasurable("the bucket did not answer in time") from None
    return done.returncode


def fetch(key, directory):
    path = Path(directory, "picture.png")
    status = bucket(["exists", key])
    if status == 1:
        raise Gone("the bucket no longer has the picture")
    if status != 0 or bucket(["get", key, str(path)]) != 0:
        raise Unmeasurable(f"the picture cannot be read from the bucket (tools/r2 status {status})")
    try:
        with open(path, "rb") as stream:
            data = stream.read(MAX_PICTURE + 1)
    finally:
        path.unlink(missing_ok=True)
    if len(data) > MAX_PICTURE:
        raise Unmeasurable("the picture is too large")
    return data


def measure_all(measurements, keys, sideways, repository):
    """The numbers of every measurement, in the order of the request. `keys` names the picture of each
    step, `sideways` holds the steps at which the app's window is wider than tall."""
    found = [None] * len(measurements)
    with removed_on_signals():
        with tempfile.TemporaryDirectory(prefix="nashi-pixels-") as directory:
            if Path(directory).resolve().is_relative_to(Path(repository).resolve()):
                raise Unmeasurable("the temporary directory is inside the repository")
            for step in dict.fromkeys(entry["step"] for entry in measurements):
                picture = Picture(fetch(keys[step], directory))
                # How a screenshot of a device on its side lies is not recorded.
                if step in sideways and picture.width < picture.height:
                    raise Unmeasurable(f"step {step}: a step with the device on its side is not measured")
                for index, entry in enumerate(measurements):
                    if entry["step"] == step:
                        found[index] = measure(picture, entry)
    return found


def document(measurements, made_from):
    return (json.dumps({"version": VERSION, "input": made_from, "measurements": measurements},
                       indent=1) + "\n").encode()


def redact(text):
    """Names no picture to a worker."""
    return re.sub(r"shots/[^\s'\"),]+", "<a picture>", text)
