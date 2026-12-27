# SPDX-License-Identifier: Apache-2.0
import base64
import signal
import sqlite3
import contextlib
import hashlib
import importlib.util
import json
import math
import os
import plistlib
from pathlib import Path
import runpy
import shutil
import signal
import statistics
import struct
import subprocess
import sys
import tempfile
import time
import unittest
import zlib


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
# Ends only what hangs: on a fully loaded machine a test program has outrun limits of 30 and 120 seconds.
HANG_LIMIT = 300


class WatchedSession:
    """A `nashi` session whose app is judged by what it does while a command waits for it to rest."""

    # More than a launch or an input of the watched apps can need, and far below what a loop reaches.
    EVALUATIONS_OF_A_STEP = 200
    PROCESSOR_SECONDS_OF_A_STEP = 60

    def __init__(self, test, scratch):
        self.test = test
        self.scratch = Path(scratch)
        self.environment = dict(os.environ,
                                NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                                NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
        self.session = None
        self.pid = None
        self.begin_step()

    def launch(self, name, executable):
        self.command("install", name, executable)
        self.session = self.command("run", name).strip()
        self.pid = int((self.scratch / ".nashi/sessions" / self.session / "pid").read_text())

    def evaluations(self):
        if self.session is None:
            return 0
        return (self.scratch / ".nashi/sessions" / self.session / "output.log").read_text().count("ROW evaluated")

    def processor_seconds(self):
        if self.pid is None:
            return 0
        status = Path(f"/proc/{self.pid}/stat").read_text()
        return sum(map(int, status.rpartition(")")[2].split()[11:13])) / os.sysconf("SC_CLK_TCK")

    def begin_step(self):
        self.step_evaluations = self.evaluations()
        self.step_seconds = self.processor_seconds()

    def judge(self):
        evaluated = self.evaluations() - self.step_evaluations
        if evaluated > self.EVALUATIONS_OF_A_STEP:
            self.test.fail(f"the app never came to rest: {evaluated} evaluations in one step")
        used = self.processor_seconds() - self.step_seconds
        if used > self.PROCESSOR_SECONDS_OF_A_STEP:
            self.test.fail(f"the app never came to rest: {used:.0f} s of processor time in one step")

    def command(self, *args):
        deadline = time.monotonic() + HANG_LIMIT
        with tempfile.TemporaryFile("w+") as output, tempfile.TemporaryFile("w+") as errors:
            process = subprocess.Popen([REPOSITORY / "nashi", *args], cwd=self.scratch, env=self.environment,
                                       stdout=output, stderr=errors)
            try:
                while process.poll() is None:
                    self.judge()
                    if time.monotonic() > deadline:
                        self.test.fail(f"hang: nashi {args[0]} did not return within {HANG_LIMIT} s")
                    time.sleep(0.05)
            finally:
                if process.poll() is None:
                    process.kill()
                    process.wait()
            self.judge()
            errors.seek(0)
            self.test.assertEqual(process.returncode, 0, errors.read())
            output.seek(0)
            return output.read()

    def rest(self):
        """Waits for the rest the session reports (docs/spec/NashiHost/VirtualClock.md), until no evaluation
        follows a report."""
        deadline = time.monotonic() + HANG_LIMIT
        while True:
            before = self.evaluations()
            self.command("clock")
            if self.evaluations() == before:
                return
            if time.monotonic() > deadline:
                self.test.fail(f"hang: the app did not stay at rest within {HANG_LIMIT} s")
MANIFEST = """// swift-tools-version: 6.0
// SPDX-License-Identifier: Apache-2.0
import PackageDescription
let package = Package(
    name: "MinimalApp",
    platforms: [.iOS(.v18)],
    targets: [.executableTarget(name: "MinimalApp")]
)
"""


def solid_png(width, height, color):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    rows = (b"\0" + bytes(color) * width) * height
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))


def png_pixels(data):
    """A reader of the opaque pixels of the 8-bit RGBA PNG that a screenshot is."""
    offset, compressed = 8, b""
    while offset < len(data):
        length, kind = struct.unpack(">I4s", data[offset:offset + 8])
        body = data[offset + 8:offset + 8 + length]
        if kind == b"IHDR":
            width, height, depth, color = struct.unpack(">IIBB", body[:10])
            assert (depth, color) == (8, 6), (depth, color)
        elif kind == b"IDAT":
            compressed += body
        offset += length + 12
    raw, stride, rows, previous = zlib.decompress(compressed), width * 4, [], bytes(width * 4)
    for y in range(height):
        kind, line = raw[y * (stride + 1)], bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for x in range(stride):
            left = line[x - 4] if x >= 4 else 0
            up = previous[x]
            corner = previous[x - 4] if x >= 4 else 0
            if kind == 1:
                line[x] = (line[x] + left) & 255
            elif kind == 2:
                line[x] = (line[x] + up) & 255
            elif kind == 3:
                line[x] = (line[x] + (left + up) // 2) & 255
            elif kind == 4:
                guess = left + up - corner
                line[x] = (line[x] + min((left, up, corner), key=lambda value: abs(guess - value))) & 255
        rows.append(line)
        previous = line
    return lambda x, y: tuple(rows[y][x * 4:x * 4 + 3])


APPEARANCE_APP = """import UIKit
import SwiftUI

func note(_ line: String) {
    let text = (try? String(contentsOfFile: %(log)s, encoding: .utf8)) ?? ""
    try! (text + line + "\\n").write(toFile: %(log)s, atomically: true, encoding: .utf8)
}

func name(_ style: UIUserInterfaceStyle) -> String { style == .dark ? "dark" : "light" }

let twoColors = UIColor { $0.userInterfaceStyle == .dark
    ? UIColor(red: 0, green: 0, blue: 1, alpha: 1) : UIColor(red: 1, green: 0, blue: 0, alpha: 1) }

final class Drawing: UIView {
    override func draw(_ rect: CGRect) {
        note("draw " + name(UITraitCollection.current.userInterfaceStyle))
        note("screen " + name(UIScreen.main.traitCollection.userInterfaceStyle))
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.setFillColor(twoColors.cgColor)
        context.fill(bounds)
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        note("layout " + name(UITraitCollection.current.userInterfaceStyle))
    }
    override func tintColorDidChange() {
        super.tintColorDidChange()
        if window != nil { note("tint " + name(traitCollection.userInterfaceStyle)) }
    }
}

final class Stamp: UIView {
    let picture = UIImage(named: "Swatch")!
    override func draw(_ rect: CGRect) { picture.draw(in: bounds) }
}

struct SheetContent: View {
    let appeared: () -> Void
    @Environment(\\.colorScheme) private var scheme
    var body: some View {
        let _ = note("sheet " + (scheme == .dark ? "dark" : "light"))
        Color(UIColor(red: scheme == .dark ? 0 : 1, green: 1, blue: 0, alpha: 1))
            .onAppear(perform: appeared)
    }
}

struct Screen: View {
    let appeared: () -> Void
    @State private var shown = true
    var body: some View {
        Color.clear.sheet(isPresented: $shown) { SheetContent(appeared: appeared) }
    }
}

class AppearanceDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIHostingController(rootView: Screen(appeared: { [weak self] in
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.cover() } }
        }))
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        note("launch " + name(controller.view.traitCollection.userInterfaceStyle) + " "
             + name(UITraitCollection.current.userInterfaceStyle) + " "
             + name(UIScreen.main.traitCollection.userInterfaceStyle))
        return true
    }

    // Views of UIKit's over the open sheet, so that the picture shows them all.
    func cover() {
        let overlay = UIView(frame: CGRect(x: 0, y: 100, width: 300, height: 180))
        let image = UIImageView(image: UIImage(named: "Swatch"))
        image.frame = CGRect(x: 20, y: 20, width: 20, height: 20)
        overlay.addSubview(image)
        let stamp = Stamp(frame: CGRect(x: 20, y: 80, width: 20, height: 20))
        overlay.addSubview(stamp)
        let dynamic = UIView(frame: CGRect(x: 120, y: 20, width: 20, height: 20))
        dynamic.backgroundColor = twoColors
        overlay.addSubview(dynamic)
        let own = UIView(frame: CGRect(x: 120, y: 80, width: 20, height: 20))
        own.overrideUserInterfaceStyle = .light
        own.backgroundColor = twoColors
        overlay.addSubview(own)
        overlay.addSubview(Drawing(frame: CGRect(x: 220, y: 80, width: 20, height: 20)))
        let field = UITextField(frame: CGRect(x: 20, y: 130, width: 200, height: 40))
        overlay.addSubview(field)
        window?.addSubview(overlay)
        _ = field.becomeFirstResponder()
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppearanceDelegate.self))
"""


def eventually(check):
    """What `check` gives once none of its assertions fails; after HANG_LIMIT the last failure stands."""
    deadline = time.monotonic() + HANG_LIMIT
    while True:
        try:
            return check()
        # The last two come of looking up a node that is not there yet.
        except (AssertionError, IndexError, StopIteration):
            if time.monotonic() > deadline:
                raise
            time.sleep(0.05)


def settled_screen(command, loaded):
    """Waits until `loaded` passes on the screen's tree and two readings agree. The readings are
    unobserved, so none of them counts towards bringing the accessibility client."""
    previous = None

    def check():
        nonlocal previous
        last, previous = previous, json.loads(command("tree", "--no-client"))
        loaded(previous)
        assert previous == last, "the screen still changes"

    eventually(check)


def tree_nodes(node):
    yield node
    for child in node["children"]:
        yield from tree_nodes(child)


class BuildTests(unittest.TestCase):
    def make_package(self, scratch, manifest=MANIFEST):
        package = Path(scratch) / "Minimal App"
        shutil.copytree(HERE / "MinimalApp", package)
        (package / "Package.swift").write_text(manifest)
        return package

    def swiftdata_disk_runner(self, scratch):
        executable = scratch / "disk-app"
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        compiled = subprocess.run(
            [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
             "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftDataDiskApp.swift"),
             *flags["link_flags"], "-o", str(executable)],
            capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(compiled.returncode, 0, compiled.stderr)

        def run(mode, directory, **environment):
            directory.mkdir(exist_ok=True)
            return subprocess.run([executable, mode], cwd=scratch,
                                  env=dict(os.environ, NASHI_DATA_CONTAINER=str(directory), **environment),
                                  capture_output=True, text=True, timeout=HANG_LIMIT)
        return run

    def test_swiftdata_disk_cross_process(self):
        with tempfile.TemporaryDirectory(prefix="nashi-swiftdata-") as scratch:
            scratch = Path(scratch)
            execute = self.swiftdata_disk_runner(scratch)

            def run(mode, directory, succeeds=True):
                result = execute(mode, directory)
                if succeeds:
                    self.assertEqual(result.returncode, 0, result.stderr)
                else:
                    self.assertNotEqual(result.returncode, 0)
                return result

            original = scratch / "original"
            original.mkdir()
            alias = scratch / "linked-directory"
            alias.symlink_to(original, target_is_directory=True)
            identifier = run("write", alias).stdout
            self.assertEqual(run("read", original).stdout, identifier)
            self.assertEqual(run("read", alias).stdout, identifier)
            run("empty", scratch / "fresh")
            run("implicit", scratch / "implicit")
            store = original / "Library/Application Support/default.store"
            saved = store.read_bytes()
            self.assertEqual(saved[:16], b"SQLite format 3\0")
            linked_file = scratch / "linked-file" / "Library/Application Support/default.store"
            linked_file.parent.mkdir(parents=True)
            linked_file.symlink_to(store)
            run("read", scratch / "linked-file", succeeds=False)
            self.assertTrue(linked_file.is_symlink())
            self.assertEqual(store.read_bytes(), saved)
            for mode in ("addedRequired", "changedType"):
                run(mode, original, succeeds=False)
                self.assertEqual(store.read_bytes(), saved)
            new_schema = scratch / "new-schema"
            shutil.copytree(original, new_schema)
            run("addedDefault", new_schema)
            run("different", original)
            self.assertEqual(run("read", original).stdout, identifier)
            saved = store.read_bytes()

            blocked = scratch / "blocked"
            blocked.mkdir()
            (blocked / "Library").write_text("not a directory")
            run("write", blocked, succeeds=False)
            store.parent.chmod(0o500)
            try:
                run("saveFailure", original)
                self.assertEqual(store.read_bytes(), saved)
            finally:
                store.parent.chmod(0o700)

            payload = b'{"deleted":[],"format":"NashiSwiftData","identifier":"00000000-0000-4000-8000-000000000001","order":0,"rows":[],"schema":[],"version":1}'
            checksum = 14695981039346656037
            for byte in payload:
                checksum = ((checksum ^ byte) * 1099511628211) & ((1 << 64) - 1)
            legacy = json.dumps({"payload": base64.b64encode(payload).decode(), "checksum": checksum},
                                sort_keys=True, separators=(",", ":")).encode()
            with sqlite3.connect(store) as database:
                page_size, = database.execute("PRAGMA page_size").fetchone()
                root_page, = database.execute(
                    "SELECT rootpage FROM sqlite_schema WHERE name = 'store_metadata'").fetchone()
            self.assertGreater(root_page, 1)
            altered = bytearray(saved)
            # The first byte of this b-tree's root page is the page type. Zero is invalid.
            altered[(root_page - 1) * page_size] = 0
            self.assertNotEqual(altered, saved)
            versioned = scratch / "wrong-version.sqlite"
            versioned.write_bytes(saved)
            with sqlite3.connect(versioned) as database:
                database.execute("PRAGMA user_version = 2")
            for invalid in (b"x" * 4096, saved[:len(saved) // 2], bytes(altered), versioned.read_bytes(), legacy):
                store.write_bytes(invalid)
                failure = run("read", original, succeeds=False)
                self.assertEqual(store.read_bytes(), invalid)
                if invalid == legacy:
                    self.assertIn(f"Earlier Nashi store at {store}. Removing it starts a new store.",
                                  failure.stderr.splitlines())
            store.write_bytes(b"")
            run("empty", original)
            self.assertTrue(store.read_bytes().startswith(b"SQLite format 3\0"))
            store.write_bytes(saved)
            self.assertEqual(run("read", original).stdout, identifier)

    def test_swiftdata_sqlite_rows_and_crash_recovery(self):
        with tempfile.TemporaryDirectory(prefix="nashi-swiftdata-sqlite-") as scratch:
            scratch = Path(scratch)
            run = self.swiftdata_disk_runner(scratch)
            library = scratch / "trace.so"
            compiled = subprocess.run(
                ["cc", "-shared", "-fPIC", str(HERE / "SwiftDataSQLiteTrace.c"), "-ldl", "-o", str(library)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)

            large = scratch / "large"
            result = run("seed", large)
            self.assertEqual(result.returncode, 0, result.stderr)
            relative_store = Path("Library/Application Support/default.store")
            with sqlite3.connect(large / relative_store) as database:
                table, = database.execute(
                    "SELECT name FROM sqlite_master WHERE type = 'table' AND name LIKE 'entity_%'").fetchone()
                self.assertEqual(database.execute(f'SELECT count(*) FROM "{table}"').fetchone(), (5000,))
                database.execute("CREATE TABLE write_audit (operation TEXT)")
                for operation in ("INSERT", "UPDATE", "DELETE"):
                    database.execute(f"""
                        CREATE TRIGGER audit_{operation} AFTER {operation} ON "{table}"
                        BEGIN INSERT INTO write_audit VALUES ('{operation}'); END
                    """)
            result = run("updateOne", large)
            self.assertEqual(result.returncode, 0, result.stderr)
            with sqlite3.connect(large / relative_store) as database:
                changes = database.execute("SELECT operation FROM write_audit").fetchall()
                self.assertGreaterEqual(len(changes), 1)
                self.assertLessEqual(len(changes), 10)
                persisted = database.execute(
                    f'SELECT count(*) FROM "{table}" WHERE attribute_76616c7565 = ?', (b"-1",)).fetchone()
                self.assertEqual(persisted, (1,))

            baseline = scratch / "baseline"
            seeded = run("seedCrash", baseline)
            self.assertEqual(seeded.returncode, 0, seeded.stderr)
            reloaded = scratch / "reload"
            seeded = run("seedReload", reloaded)
            self.assertEqual(seeded.returncode, 0, seeded.stderr)
            result = run("reload", reloaded, LD_PRELOAD=str(library), NASHI_TEST_TRACE_READS="1")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stderr.splitlines().count("entity row scan"), 3, result.stderr)

            for point in range(1, 21):
                with self.subTest(point=point):
                    interrupted = scratch / f"interrupted-{point}"
                    shutil.copytree(baseline, interrupted)
                    killed = run("crashSave", interrupted, LD_PRELOAD=str(library), NASHI_TEST_SAVE_STOP=str(point))
                    self.assertEqual(killed.returncode, -signal.SIGKILL, killed.stderr)
                    if point == 19:
                        store = interrupted / relative_store
                        self.assertTrue(store.with_name(store.name + "-journal").is_file())
                        self.assertNotEqual(store.read_bytes(), (baseline / relative_store).read_bytes())
                    reopened = run("inspectCrash", interrupted)
                    self.assertEqual(reopened.returncode, 0, reopened.stderr)
                    start = 100 if point == 20 else 0
                    expected = ",".join(map(str, range(start, start + 18)))
                    self.assertEqual(reopened.stdout.strip(), expected)

    def test_swiftdata_saves_after_a_no_action_batch_delete(self):
        with tempfile.TemporaryDirectory(prefix="nashi-swiftdata-") as scratch:
            scratch = Path(scratch)
            executable = scratch / "no-action-app"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftDataNoActionApp.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            result = subprocess.run([executable], cwd=scratch,
                                    env=dict(os.environ, NASHI_DATA_CONTAINER=str(scratch)),
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stderr)

    def test_network_fixtures(self):
        with tempfile.TemporaryDirectory(prefix="nashi-network-") as scratch:
            scratch = Path(scratch)
            executable = scratch / "network-app"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 *flags["swiftc_flags"], str(HERE / "NetworkFixtureApp.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)

            def command(*args, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result

            command("install", "network-app", executable)
            fixtures = scratch / "fixtures"
            fixtures.mkdir()
            manifest = scratch / "scenario.json"
            (fixtures / "text").write_text("fixture contents")
            (fixtures / ".binary").write_bytes(bytes([0, 255, 13, 10]))
            responses = [
                {"method": "GET", "url": "https://first.invalid/items?q=one",
                 "file": "fixtures/text", "contentType": "text/plain",
                 "status": 201, "headers": {"X-Fixture": "first"}},
                {"method": "GET", "url": "https://second.invalid/image",
                 "file": ".binary", "contentType": "application/octet-stream"},
            ]
            scenario = {"version": 1, "fixtures": responses, "steps": []}
            manifest.write_text(json.dumps(scenario))
            session = command("run", "network-app", "--fixtures", fixtures, "--wait").stdout.strip()
            log = scratch / ".nashi/sessions" / session / "output.log"
            self.assertEqual(log.read_text(), "missing fixture: https://first.invalid/items?q=two\nfixture loads verified\n")
            app_session = command("run", "network-app", "--fixtures", scratch, "--wait").stdout.strip()
            self.assertEqual((scratch / ".nashi/sessions" / app_session / "output.log").read_text(), log.read_text())

            for invalid_status in (True, 99, 600, 200.0, float("nan"), float("inf")):
                responses[0]["status"] = invalid_status
                manifest.write_text(json.dumps(scenario))
                result = command("run", "network-app", "--fixtures", fixtures, "--wait", status=1)
                self.assertIn("invalid fixture status for https://first.invalid/items?q=one", result.stderr)
            responses[0]["status"] = 201
            manifest.write_text(json.dumps(scenario))
            body = fixtures / "text"
            body.unlink()
            for kind in ("directory", "symlink", "fifo"):
                if kind == "directory":
                    body.mkdir()
                elif kind == "symlink":
                    body.symlink_to(fixtures / ".binary")
                else:
                    os.mkfifo(body)
                result = command("run", "network-app", "--fixtures", fixtures, "--wait", status=1)
                self.assertIn(f"{body} must be a regular file", result.stderr)
                if kind == "directory":
                    body.rmdir()
                else:
                    body.unlink()
            result = command("run", "network-app", "--fixtures", fixtures, "--wait", status=1)
            self.assertIn(str(body), result.stderr)
            (fixtures / "Text").write_text("fixture contents")
            result = command("run", "network-app", "--fixtures", fixtures, "--wait", status=1)
            self.assertIn(str(body), result.stderr)
            manifest.write_text('{"https://first.invalid/": {}, "https://first.invalid/": {}}')
            result = command("run", "network-app", "--fixtures", fixtures, "--wait", status=1)
            self.assertIn("duplicate fixture key https://first.invalid/", result.stderr)
            scenario["fixtures"] = [responses[1], responses[1]]
            manifest.write_text(json.dumps(scenario))
            result = command("run", "network-app", "--fixtures", fixtures, "--wait", status=1)
            self.assertIn("duplicate fixture for GET https://second.invalid/image", result.stderr)
            self.assertEqual({path.name for path in (scratch / ".nashi/sessions").iterdir()},
                             {session, app_session, "latest"})

    def test_coretext_liberation_sans_measurement(self):
        with tempfile.TemporaryDirectory(prefix="nashi-coretext-") as scratch:
            executable = Path(scratch) / "measure"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 *flags["swiftc_flags"], str(HERE / "CoreTextMeasure.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            command = [executable, REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf",
                       REPOSITORY / "conformance/fonts/BIZUDGothic-Regular.ttf"]
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"),
                               NASHI_SYSTEM_FONT_JAPANESE_REGULAR=str(REPOSITORY / "conformance/fonts/BIZUDGothic-Regular.ttf"))
            result = subprocess.run(command, env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout, "")
            self.assertEqual(result.stderr, "")
            for mode, variable in (("systemRegular", "NASHI_SYSTEM_FONT_REGULAR"),
                                   ("systemBold", "NASHI_SYSTEM_FONT_BOLD"),
                                   ("systemFallback", "NASHI_SYSTEM_FONT_REGULAR")):
                with self.subTest(mode=mode, setting="only the requested face"):
                    settings = {key: value for key, value in environment.items()
                                if not key.startswith("NASHI_SYSTEM_FONT_") or key == variable}
                    accepted = subprocess.run([*command, mode], cwd=scratch, env=settings,
                                              capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertEqual(accepted.returncode, 0, accepted.stderr)
                for value, diagnostic in ((None, "is absent"), ("", "is empty"),
                                          ("relative.ttf", "is not an absolute path"),
                                          (str(Path(scratch) / "absent.ttf"), "names no readable font file"),
                                          (scratch, "names no readable font file")):
                    with self.subTest(mode=mode, value=value):
                        settings = dict(environment)
                        if value is None:
                            del settings[variable]
                        else:
                            settings[variable] = value
                        rejected = subprocess.run([*command, mode], cwd=scratch, env=settings,
                                                  capture_output=True, text=True, timeout=HANG_LIMIT)
                        self.assertNotEqual(rejected.returncode, 0)
                        self.assertIn(f"{variable} {diagnostic}", rejected.stderr)
            for mode, member in (("missingFont", "CTLineCreateWithAttributedString(_:)"),
                                 ("mixedFonts", "CTFramesetterCreateWithAttributedString(_:)"),
                                 ("otherAttribute", "CTLineCreateWithAttributedString(_:)"),
                                 ("tabLine", "CTLineCreateWithAttributedString(_:)"),
                                 ("tabFrame", "CTFramesetterCreateWithAttributedString(_:)"),
                                 ("unmappedLine", "CTLineCreateWithAttributedString(_:)"),
                                 ("unmappedFrame", "CTFramesetterCreateWithAttributedString(_:)"),
                                 ("narrowSpace", "CTLineCreateWithAttributedString(_:)"),
                                 ("frameAttributes", "CTFramesetterCreateFrame(_:_:_:_:)"),
                                 ("hangingUnrecorded", "CTLineGetBoundsWithOptions.useHangingPunctuation"),
                                 ("rightToLeft", "CTLineGetOffsetForStringIndex(_:_:_:)"),
                                 ("matrixOffset", "CTLineGetOffsetForStringIndex(_:_:_:)"),
                                 ("matrixIndex", "CTLineGetStringIndexForPosition(_:_:)"),
                                 ("matrixCarets", "CTLineEnumerateCaretOffsets(_:_:)"),
                                 ("matrixBounds", "CTLineGetBoundsWithOptions(_:_:)"),
                                 ("matrixLanguageExtents", "CTLineGetBoundsWithOptions(_:_:)"),
                                 ("squeezeKana", "CTLineCreateJustifiedLine(_:_:_:)"),
                                 ("cutComposed", "CTLineCreateTruncatedLine(_:_:_:_:)"),
                                 ("cutComposedBehindJoined", "CTLineCreateTruncatedLine(_:_:_:_:)"),
                                 ("squeezeComposedKana", "CTLineCreateJustifiedLine(_:_:_:)"),
                                 ("cutEmSpace", "CTLineCreateTruncatedLine(_:_:_:_:)"),
                                 ("cutSpaceRun", "CTLineCreateTruncatedLine(_:_:_:_:)"),
                                 ("justifiedOffsets", "CTLineGetOffsetForStringIndex(_:_:_:)"),
                                 ("justifiedStrippedCut", "CTLineCreateTruncatedLine(_:_:_:_:)")):
                with self.subTest(mode=mode):
                    rejected = subprocess.run([*command, mode], cwd=scratch, env=environment,
                                              capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertNotEqual(rejected.returncode, 0)
                    self.assertIn(f"nashi: unimplemented API reached: {member} (declared at ", rejected.stderr)
            for mode in ("drawTruncated", "drawTab"):
                with self.subTest(mode=mode):
                    drawn = subprocess.run([*command, mode], cwd=scratch, env=environment,
                                           capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertEqual(drawn.returncode, 0, drawn.stderr)
                    self.assertEqual(drawn.stderr, "")
            with self.subTest(mode="unregisterTwice"):
                answered = subprocess.run([*command, "unregisterTwice"], cwd=scratch, env=environment,
                                          capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(answered.returncode, 0, answered.stderr)

    def test_default_system_fonts_and_overrides(self):
        with tempfile.TemporaryDirectory(prefix="nashi-default-fonts-") as scratch:
            package = self.make_package(scratch)
            source = package / "Sources/MinimalApp/main.swift"
            shutil.copyfile(HERE / "DefaultSystemFonts.swift", source)
            environment = {key: value for key, value in os.environ.items()
                           if not key.startswith("NASHI_SYSTEM_FONT_")}
            built = subprocess.run([REPOSITORY / "nashi", "build", package, "--json"],
                                   env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(built.returncode, 0, built.stderr)
            paths = json.loads(built.stdout)
            fonts = REPOSITORY / "ThirdParty/liberation-fonts"
            bundled = Path(paths["bundle"]) / ".nashi-system-fonts"
            self.assertEqual({p.name for p in bundled.iterdir()}, {p.name for p in fonts.iterdir()})
            for file in fonts.iterdir():
                self.assertEqual((bundled / file.name).read_bytes(), file.read_bytes())
            invalid = Path(scratch) / "invalid.ttf"
            invalid.write_text("not a font")
            override = REPOSITORY / "conformance/fonts/BIZUDGothic-Regular.ttf"
            for style, variable in (("Regular", "REGULAR"), ("Bold", "BOLD"),
                                    ("Italic", "ITALIC"), ("BoldItalic", "BOLD_ITALIC")):
                variable = "NASHI_SYSTEM_FONT_" + variable
                for setting, expected in ((None, fonts / f"LiberationSans-{style}.ttf"),
                                          (str(override), override)):
                    with self.subTest(style=style, setting=setting):
                        settings = dict(environment)
                        if setting is not None:
                            settings[variable] = setting
                        result = subprocess.run([paths["executable"], style, expected], cwd=scratch,
                                                env=settings, capture_output=True, text=True, timeout=HANG_LIMIT)
                        self.assertEqual(result.returncode, 0, result.stderr)
                        self.assertEqual(result.stdout, "font verified\n")
                launched = subprocess.run([REPOSITORY / "nashi", "run", package, "--wait", "--arg", style,
                                           "--arg", fonts / f"LiberationSans-{style}.ttf"], cwd=scratch,
                                          env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(launched.returncode, 0, launched.stderr)
                log = Path(scratch) / ".nashi/sessions" / launched.stdout.strip() / "output.log"
                self.assertEqual(log.read_text(), "font verified\n")
                for value, diagnostic in (("", "is empty"), ("relative.ttf", "is not an absolute path"),
                                          (str(invalid), "names no readable font file"),
                                          (str(invalid.with_name("missing.ttf")), "names no readable font file")):
                    with self.subTest(style=style, value=value):
                        settings = dict(environment, **{variable: value})
                        result = subprocess.run([paths["executable"], style, override], cwd=scratch,
                                                env=settings, capture_output=True, text=True, timeout=HANG_LIMIT)
                        self.assertNotEqual(result.returncode, 0)
                        self.assertIn(f"{variable} {diagnostic}", result.stderr)

    def test_default_system_font_falls_back_for_japanese(self):
        with tempfile.TemporaryDirectory(prefix="nashi-fallback-fonts-") as scratch:
            package = self.make_package(scratch)
            shutil.copyfile(HERE / "DefaultFallbackFonts.swift", package / "Sources/MinimalApp/main.swift")
            environment = {key: value for key, value in os.environ.items()
                           if not key.startswith("NASHI_SYSTEM_FONT_")}
            built = subprocess.run([REPOSITORY / "nashi", "build", package, "--json"],
                                   env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(built.returncode, 0, built.stderr)
            paths = json.loads(built.stdout)
            fonts = REPOSITORY / "ThirdParty/biz-udgothic"
            bundled = Path(paths["bundle"]) / ".nashi-fallback-fonts"
            self.assertEqual({p.name for p in bundled.iterdir()}, {p.name for p in fonts.iterdir()})
            for file in fonts.iterdir():
                self.assertEqual((bundled / file.name).read_bytes(), file.read_bytes())

            def run(mode, **settings):
                return subprocess.run([paths["executable"], mode, REPOSITORY], cwd=scratch,
                                      env=dict(environment, **settings), capture_output=True, text=True, timeout=HANG_LIMIT)

            def trapped(result, member):
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(f"nashi: unimplemented API reached: {member} (declared at ", result.stderr)

            verified = run("verify")
            self.assertEqual(verified.returncode, 0, verified.stderr)
            self.assertEqual(verified.stdout, "fallback verified\n")
            # A named font does not cascade.
            trapped(run("named"), "NSString.size(withAttributes:)")
            variable = "NASHI_SYSTEM_FONT_JAPANESE_REGULAR"
            latin = REPOSITORY / "ThirdParty/liberation-fonts/LiberationSans-Regular.ttf"
            trapped(run("system", **{variable: str(latin)}), "NSString.size(withAttributes:)")
            for value, diagnostic in (("", "is empty"), ("relative.ttf", "is not an absolute path"),
                                      (str(Path(scratch) / "missing.ttf"), "names no readable font file")):
                with self.subTest(value=value):
                    result = run("system", **{variable: value})
                    self.assertNotEqual(result.returncode, 0)
                    self.assertIn(f"{variable} {diagnostic}", result.stderr)
            staged = bundled / "BIZUDGothic-Regular.ttf"
            staged.write_text("not a font")
            damaged = run("system")
            self.assertNotEqual(damaged.returncode, 0)
            self.assertIn(f"{variable} is absent and no readable default font exists at", damaged.stderr)
            staged.unlink()
            trapped(run("system"), "NSString.size(withAttributes:)")

    def test_session_requests(self):
        with tempfile.TemporaryDirectory(prefix="nashi-requests-") as scratch:
            scratch = Path(scratch) / ("nested-" + "x" * 100)
            scratch.mkdir()
            executable = scratch / "provider"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 *flags["swiftc_flags"], str(HERE / "SessionProvider.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)

            def command(*args, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result

            command("install", "provider", executable)
            sessions = scratch / ".nashi/sessions"
            pids = []
            try:
                def launch(*args):
                    session = command("run", "provider", *args).stdout.strip()
                    pids.append(int((sessions / session / "pid").read_text()))
                    return session

                provided = launch()
                document = '{"root":{"class":"FixedView","frame":[0,0,1,1]}}'
                self.assertEqual(command("tree").stdout, document + "\n")
                for flag in ("--no-client", "--bring-client"):
                    self.assertEqual(command("tree", flag).stdout, document + "\n")
                image = scratch / "capture.png"
                self.assertEqual(command("screenshot", "-o", image).stdout, str(image) + "\n")
                verified = subprocess.run([executable, "verify", image], capture_output=True,
                                          text=True, timeout=HANG_LIMIT)
                self.assertEqual(verified.returncode, 0, verified.stderr)

                launch("--arg", "empty")
                for observation, args in (("tree", []), ("screenshot", ["-o", scratch / "missing.png"])):
                    result = command(observation, *args, status=1)
                    self.assertEqual(result.stdout, "")
                    self.assertEqual(result.stderr, f"nashi: session provides no {observation}\n")
                self.assertFalse((scratch / "missing.png").exists())
                self.assertEqual(command("tree", "--session", provided).stdout, document + "\n")
                command("screenshot", "--session", provided, "-o", image)
                self.assertIn("session rejected text input", command("type", "unfocused", "--session", provided, status=1).stderr)
                for point in ("NaN,0", "0,inf", "-inf,0", "1e309,0", "1e308,0", "0", "1,0", "-1,0"):
                    with self.subTest(point=point):
                        command("tap", "--session", provided, "--", point, status=1)
                command("tap", "0.5,0.5", "--session", provided)
                self.assertEqual(command("tree", "--session", provided).stdout, "{}\n")
                text = '{"typed":"こんにちは"}'
                command("type", "--session", provided, "--", text)
                self.assertEqual(command("tree", "--session", provided).stdout, text + "\n")
                command("type", "", "--session", provided, status=1)
                # Malformed wire requests must fail without changing the focused input.
                import socket
                fd = os.open(sessions / provided, os.O_DIRECTORY | os.O_RDONLY)
                try:
                    def payload(kind, body):
                        return bytes([kind]) + len(body).to_bytes(4, "big") + body
                    for packet, diagnostic in (
                        (b"\x03\x00", "incomplete input length"),
                        (b"\x04" + (1_048_577).to_bytes(4, "big"), "invalid input payload"),
                        (payload(4, b"\xff"), "invalid input payload"),
                        (payload(4, b""), "invalid input payload"),
                        (payload(3, b"nan,0"), "invalid tap coordinates"),
                        (payload(3, b"1e309,0"), "invalid tap coordinates"),
                    ):
                        with self.subTest(packet=packet), socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as client:
                            client.settimeout(HANG_LIMIT)
                            client.connect(f"/proc/self/fd/{fd}/requests.sock")
                            client.sendall(packet)
                            client.shutdown(socket.SHUT_WR)
                            with client.makefile("rb") as response:
                                header = response.read(9)
                                self.assertEqual(len(header), 9)
                                self.assertEqual(header[0], 1)
                                body = response.read()
                                self.assertEqual(len(body), int.from_bytes(header[1:], "big"))
                                self.assertEqual(body.decode(), diagnostic)
                finally:
                    os.close(fd)
                self.assertEqual(command("tree", "--session", provided).stdout, text + "\n")
                for mode in ("invalid-scale", "invalid-width", "invalid-height", "overflow", "invalid-buffer"):
                    session = launch("--arg", mode)
                    result = command("screenshot", "--session", session, "-o", scratch / "invalid.png", status=1)
                    self.assertEqual(result.stderr, "nashi: session provided an invalid RGBA image\n")
                    self.assertFalse((scratch / "invalid.png").exists())

                command("install", "silent", "/bin/sleep")
                silent = command("run", "silent", "--arg", "30").stdout.strip()
                pids.append(int((sessions / silent / "pid").read_text()))
                silent_dir = sessions / silent
                (silent_dir / ".requests.sock").touch()
                (silent_dir / "Requests.sock").touch()
                for observation in ("tree", "screenshot"):
                    result = command(observation, status=1)
                    self.assertEqual(result.stderr, f"nashi: session provides no {observation} (no request server)\n")
                self.assertFalse((scratch / "screenshot.png").exists())
                endpoint = silent_dir / "requests.sock"
                for kind in ("file", "directory", "symlink", "fifo"):
                    with self.subTest(kind=kind):
                        if kind == "file":
                            endpoint.touch()
                        elif kind == "directory":
                            endpoint.mkdir()
                        elif kind == "symlink":
                            endpoint.symlink_to(silent_dir / ".requests.sock")
                        else:
                            os.mkfifo(endpoint)
                        result = command("tree", status=1)
                        self.assertEqual(result.stderr, f"nashi: {endpoint} must be a socket\n")
                        if kind == "directory":
                            endpoint.rmdir()
                        else:
                            endpoint.unlink()
            finally:
                for pid in pids:
                    os.kill(pid, signal.SIGTERM)

    def test_running_app_screenshot_renders_view_colors_at_device_scale(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-screenshot-") as scratch:
            package = self.make_package(scratch)
            source = package / "Sources/MinimalApp/main.swift"
            source.write_text(source.read_text() + """
class ScreenshotAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        let red = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 40))
        red.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
        controller.view.addSubview(red)
        let blue = UIView(frame: CGRect(x: 200, y: 300, width: 40, height: 30))
        blue.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
        controller.view.addSubview(blue)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(ScreenshotAppDelegate.self))
""")
            verifier = Path(scratch) / "verifier"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 *flags["swiftc_flags"], str(HERE / "SessionProvider.swift"),
                 *flags["link_flags"], "-o", str(verifier)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                image = Path(scratch) / "window.png"
                self.assertEqual(command("screenshot", "-o", image)["path"], str(image))
                verified = subprocess.run([verifier, "verify-window", image], capture_output=True,
                                          text=True, timeout=HANG_LIMIT)
                self.assertEqual(verified.returncode, 0, verified.stderr)
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_named_system_font_picture(self):
        # docs/spec/SwiftUI/NamedSystemFonts.md.
        with tempfile.TemporaryDirectory(prefix="nashi-named-fonts-") as scratch:
            package = self.make_package(scratch)
            shutil.copyfile(HERE / "NamedSystemFontsApp.swift", package / "Sources/MinimalApp/main.swift")
            environment = {key: value for key, value in os.environ.items()
                           if not key.startswith(("NASHI_SYSTEM_FONT_", "NASHI_NAMED_FONT_"))}

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            bundle = Path(command("build")["bundle"])
            for name in ("m-plus-rounded-1c/MPLUSRounded1c-Regular.ttf", "m-plus-rounded-1c/LICENSE.txt"):
                self.assertEqual((bundle / ".nashi-named-fonts" / Path(name).name).read_bytes(),
                                 (REPOSITORY / "ThirdParty" / name).read_bytes())
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                image = Path(scratch) / "window.png"
                command("screenshot", "-o", image)
                pixel = png_pixels(image.read_bytes())
            finally:
                os.kill(pid, signal.SIGTERM)

            def ink(top):
                # The dark pixels of the band 60 points high from `top`, at the device's scale of 3.
                return {(x, y - top * 3) for y in range(top * 3, (top + 60) * 3) for x in range(0, 402 * 3)
                        if max(pixel(x, y)) < 128}

            def box(dots):
                self.assertTrue(dots)
                xs, ys = [x for x, _ in dots], [y for _, y in dots]
                return min(xs) / 3, min(ys) / 3, (max(xs) + 1) / 3, (max(ys) + 1) / 3

            field, system, line, hosted = (ink(top) for top in (100, 180, 260, 340))
            boxes = [box(dots) for dots in (field, system, line, hosted)]
            for (left, top, right, bottom) in boxes:
                self.assertTrue(8 < top < 30 and 30 < bottom < 52, boxes)
                self.assertTrue(100 < right - left < 180, boxes)
            for left, *_ in boxes[:3]:
                self.assertTrue(20 <= left < 30, boxes)
            # The hosted text is centered in its 402 points.
            self.assertAlmostEqual((boxes[3][0] + boxes[3][2]) / 2, 201, delta=3, msg=boxes)
            self.assertAlmostEqual(boxes[0][0], boxes[2][0], delta=1, msg=boxes)
            # UIKit, Core Text and SwiftUI draw one face, and it is not the system font's.
            for other in (boxes[2], boxes[3]):
                self.assertAlmostEqual(other[2] - other[0], boxes[0][2] - boxes[0][0], delta=1, msg=boxes)
                self.assertAlmostEqual(other[3] - other[1], boxes[0][3] - boxes[0][1], delta=1, msg=boxes)
            self.assertNotEqual(field, system)
            left, top, right, bottom = box(ink(420))
            self.assertTrue(20 <= left < 30 and 8 < top < 30 and 30 < bottom < 52 and 100 < right - left < 180,
                            (left, top, right, bottom))
            # Nothing is drawn between the bands' texts.
            for y in (90, 170, 250, 330, 410, 490):
                self.assertEqual([x for x in range(402 * 3) if max(pixel(x, y * 3)) < 128], [], y)

    def test_appearance_at_launch_and_changed_in_a_session(self):
        # docs/spec/NashiHost/SessionRequests.md, "Appearance".
        with tempfile.TemporaryDirectory(prefix="nashi-app-appearance-") as scratch:
            package = self.make_package(scratch, MANIFEST.replace(
                'name: "MinimalApp")]', 'name: "MinimalApp", resources: [.process("Assets.xcassets")])]'))
            catalog = package / "Sources/MinimalApp/Assets.xcassets"
            swatch = catalog / "Swatch.imageset"
            swatch.mkdir(parents=True)
            metadata = {"author": "xcode", "version": 1}
            (catalog / "Contents.json").write_text(json.dumps({"info": metadata}))
            (swatch / "Contents.json").write_text(json.dumps({"info": metadata, "images": [
                {"idiom": "universal", "scale": "3x", "filename": "any.png"},
                {"idiom": "universal", "scale": "3x", "filename": "dark.png",
                 "appearances": [{"appearance": "luminosity", "value": "dark"}]}]}))
            (swatch / "any.png").write_bytes(solid_png(30, 30, (255, 128, 0)))
            (swatch / "dark.png").write_bytes(solid_png(30, 30, (0, 128, 255)))
            log = Path(scratch) / "appearance.log"
            (package / "Sources/MinimalApp/main.swift").write_text(APPEARANCE_APP % {"log": json.dumps(str(log))})

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stdout + result.stderr)
                return result.stdout

            command("build")
            command("run", "--appearance", "blue", status=2)
            for start in ("light", "dark"):
                other = "dark" if start == "light" else "light"
                with self.subTest(start=start):
                    log.write_text("")
                    session = json.loads(command("run", "--appearance", start, "--json"))["session"]
                    pid = int((package / ".nashi/sessions" / session / "pid").read_text())
                    try:
                        command("set", "appearance", "sepia", status=2)
                        self.check_appearance(command, scratch, start)
                        self.assertIn(f"launch {start} {start} {start}\n", log.read_text())
                        self.assertIn(f"screen {start}\n", log.read_text())
                        log.write_text("")
                        self.assertEqual(command("set", "appearance", other), f"appearance: {other}\n")
                        self.check_appearance(command, scratch, other)
                        lines = log.read_text().splitlines()
                        for call in ("draw", "layout", "tint", "screen"):
                            self.assertIn(f"{call} {other}", lines)
                            self.assertNotIn(f"{call} {start}", lines)
                        self.assertIn(f"sheet {other}", lines)
                        self.assertEqual(json.loads(command("set", "appearance", start, "--json")),
                                         {"appearance": start})
                        self.check_appearance(command, scratch, start)
                    finally:
                        os.kill(pid, signal.SIGTERM)

    def check_appearance(self, command, scratch, style):
        dark = style == "dark"
        command("tree")
        image = Path(scratch) / "appearance.png"
        command("screenshot", "-o", str(image))
        pixel = png_pixels(image.read_bytes())
        # The points are those of APPEARANCE_APP, at the device's scale of 3.
        def at(x, y):
            return pixel(x * 3, y * 3)
        self.assertEqual(at(30, 130), (0, 128, 255) if dark else (255, 128, 0), "catalog image")
        self.assertEqual(at(30, 190), (0, 128, 255) if dark else (255, 128, 0), "drawn catalog image")
        self.assertEqual(at(130, 130), (0, 0, 255) if dark else (255, 0, 0), "dynamic color")
        self.assertEqual(at(130, 190), (255, 0, 0), "a view's own light style")
        self.assertEqual(at(230, 190), (0, 0, 255) if dark else (255, 0, 0), "color drawn by draw(_:)")
        self.assertEqual(at(350, 450), (0, 255, 0) if dark else (255, 255, 0), "SwiftUI colorScheme in a sheet")
        # The keyboard's ground, left of its second row, and the home indicator below it.
        self.assertEqual(max(at(4, 874 - 200)) < 100, dark, at(4, 874 - 200))
        self.assertEqual(at(201, 863), (255, 255, 255) if dark else (0, 0, 0), "system chrome")

    def test_lifecycle_command_moves_a_running_app(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-lifecycle-") as scratch:
            package = self.make_package(scratch)
            log = Path(scratch) / "lifecycle.log"
            (package / "Sources/MinimalApp/main.swift").write_text("""import Foundation
import UIKit

func note(_ name: String) {
    let text = (try? String(contentsOfFile: %(log)s, encoding: .utf8)) ?? ""
    try! (text + name + "\\n").write(toFile: %(log)s, atomically: true, encoding: .utf8)
}

class LifeCycleDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
    func applicationDidEnterBackground(_ application: UIApplication) { note("background") }
    func applicationWillEnterForeground(_ application: UIApplication) { note("foreground") }
    func applicationWillTerminate(_ application: UIApplication) { note("terminate") }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(LifeCycleDelegate.self))
""" % {"log": json.dumps(str(log))})

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result.stderr

            command("build")
            command("run")
            command("tree")
            command("lifecycle", "background")
            self.assertEqual(log.read_text(), "background\n")
            self.assertIn("not in the foreground", command("tap", "10,10", status=1))
            command("lifecycle", "foreground")
            self.assertEqual(log.read_text(), "background\nforeground\n")
            command("tap", "10,10")
            self.assertIn("memory-warning", command("lifecycle", "memory-warning", status=4))
            command("lifecycle", "terminate")
            self.assertEqual(log.read_text(), "background\nforeground\nterminate\n")
            command("tree", status=1)

    def test_orientation_command_turns_a_running_app(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-orientation-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text("""import UIKit

class UprightController: UIViewController {
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { upright ? .portrait : .all }
    var upright = false
    override func viewDidLoad() {
        super.viewDidLoad()
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggle)))
    }
    @objc func toggle() {
        upright.toggle()
        setNeedsUpdateOfSupportedInterfaceOrientations()
    }
}

class TurningDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UprightController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(TurningDelegate.self))
""")

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result.stdout

            def size():
                return json.loads(command("tree"))["frame"][2:]

            command("build")
            command("run")
            self.assertEqual(size(), [402, 874])
            command("set", "orientation", "landscape")
            self.assertEqual(size(), [874, 402])
            picture = Path(scratch) / "landscape.png"
            command("screenshot", "-o", str(picture))
            self.assertEqual(struct.unpack(">II", picture.read_bytes()[16:24]), (2622, 1206))
            # A controller that stops supporting the shown orientation turns it back, and keeps
            # the device's turn until it supports it again.
            command("tap", "100,100")
            self.assertEqual(size(), [402, 874])
            command("set", "orientation", "landscape")
            self.assertEqual(size(), [402, 874])
            command("tap", "100,100")
            self.assertEqual(size(), [874, 402])
            command("set", "orientation", "portrait")
            self.assertEqual(size(), [402, 874])
            command("lifecycle", "terminate")

    def test_info_plist_orientations_bound_what_a_session_turns_to(self):
        upright, side = [402, 874], [874, 402]
        names = lambda *names: ["UIInterfaceOrientation" + name for name in names]
        portrait = names("Portrait")
        both = names("Portrait", "LandscapeLeft", "LandscapeRight")
        landscape = names("LandscapeLeft", "LandscapeRight")
        key = "UISupportedInterfaceOrientations"
        # The entries of each app's Info.plist, then its size at launch, turned on its side and upright.
        apps = {
            "fewer than the default": ({key: portrait}, upright, upright, upright),
            "iPhone variant narrower": ({key: both, key + "~iphone": portrait}, upright, upright, upright),
            "iPhone variant wider": ({key: portrait, key + "~iphone": both}, upright, side, upright),
            "iPad variant only": ({key: both, key + "~ipad": portrait}, upright, side, upright),
            "platform and device before device": (
                {key: portrait, key + "~iphone": portrait, key + "-iphoneos~iphone": both}, upright, side, upright),
            "only landscape": ({key: landscape}, side, side, side),
            "delegate allows more": ({key: portrait, "DelegateAllowsAll": True}, upright, side, upright),
        }
        with tempfile.TemporaryDirectory(prefix="nashi-app-listed-orientations-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text("""import UIKit

class ListedDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

class AllowingDelegate: ListedDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .all
    }
}
let allows = Bundle.main.object(forInfoDictionaryKey: "DelegateAllowsAll") != nil
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil,
                  NSStringFromClass(allows ? AllowingDelegate.self : ListedDelegate.self))
""")
            plain = plistlib.loads((package / "Info.plist").read_bytes())

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def size():
                return json.loads(command("tree"))["frame"][2:]

            for app, (entries, launched, turned, returned) in apps.items():
                with self.subTest(app):
                    (package / "Info.plist").write_bytes(plistlib.dumps({**plain, **entries}))
                    command("build")
                    command("run")
                    self.assertEqual(size(), launched)
                    command("set", "orientation", "landscape")
                    self.assertEqual(size(), turned)
                    command("set", "orientation", "portrait")
                    self.assertEqual(size(), returned)
                    command("lifecycle", "terminate")

    def test_swiftui_app_that_lists_only_landscape_starts_on_its_side(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-swiftui-landscape-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").unlink()
            log = Path(scratch) / "offered.log"
            (package / "Sources/MinimalApp/App.swift").write_text("""import SwiftUI

@main struct MinimalApp: App {
    var body: some Scene {
        WindowGroup {
            GeometryReader { proxy in
                Color.clear.onAppear {
                    try! "\\(Int(proxy.size.width)) by \\(Int(proxy.size.height))".write(
                        toFile: "LOG", atomically: true, encoding: .utf8)
                }
            }
        }
    }
}
""".replace("LOG", str(log)))
            plain = plistlib.loads((package / "Info.plist").read_bytes())
            (package / "Info.plist").write_bytes(plistlib.dumps(
                {**plain, "UISupportedInterfaceOrientations": ["UIInterfaceOrientationLandscapeRight"]}))

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("build")
            command("run")
            self.assertEqual(json.loads(command("tree"))["frame"][2:], [874, 402])
            # The window's safe area in landscape.
            self.assertEqual(log.read_text(), "750 by 382")
            command("lifecycle", "terminate")

    def test_network_command_changes_what_path_monitors_report(self):
        # docs/spec/Network/PathMonitor.md, N1-N4: no golden can show an offline path.
        with tempfile.TemporaryDirectory(prefix="nashi-app-path-") as scratch:
            package = self.make_package(scratch)
            log = Path(scratch) / "path.log"
            (package / "Sources/MinimalApp/main.swift").write_text("""import Foundation
import Network
import UIKit

let lock = NSLock()
func note(_ line: String) {
    lock.lock()
    defer { lock.unlock() }
    let text = (try? String(contentsOfFile: %(log)s, encoding: .utf8)) ?? ""
    try! (text + line + "\\n").write(toFile: %(log)s, atomically: true, encoding: .utf8)
}

func watch(_ name: String, on queue: DispatchQueue) -> NWPathMonitor {
    let monitor = NWPathMonitor()
    monitor.pathUpdateHandler = { [weak monitor] path in
        note("\\(name) \\(path.status) \\(monitor!.currentPath.status)")
    }
    monitor.start(queue: queue)
    return monitor
}

class PathDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var monitors: [NWPathMonitor] = []
    var cancelled: NWPathMonitor?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        monitors = [watch("main", on: .main), watch("other", on: DispatchQueue.global())]
        cancelled = watch("cancelled", on: .main)
        _ = watch("unreferenced", on: .main)
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIViewController()
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
    func applicationDidEnterBackground(_ application: UIApplication) {
        cancelled?.cancel()
        note("kept \\(cancelled!.currentPath.status) \\(cancelled!.pathUpdateHandler == nil)")
        monitors.append(watch("late", on: .main))
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(PathDelegate.self))
""" % {"log": json.dumps(str(log))})

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)

            seen = 0

            def added():
                nonlocal seen
                lines = log.read_text().splitlines()
                new, seen = lines[seen:], len(lines)
                return sorted(new)

            def all_of(status, *names):
                return sorted(f"{name} {status} {status}" for name in names)

            command("build")
            command("run")
            command("tree")
            deadline = time.monotonic() + HANG_LIMIT
            while not (log.exists() and len(log.read_text().splitlines()) == 4):
                self.assertLess(time.monotonic(), deadline, "no first delivery")
                time.sleep(0.02)
            self.assertEqual(added(), all_of("satisfied", "main", "other", "cancelled", "unreferenced"))
            command("network", "online")
            self.assertEqual(added(), [])
            command("network", "offline")
            self.assertEqual(added(), all_of("unsatisfied", "main", "other", "cancelled", "unreferenced"))
            command("network", "offline")
            self.assertEqual(added(), [])
            command("lifecycle", "background")
            command("tree")
            self.assertEqual(added(), ["kept unsatisfied true", "late unsatisfied unsatisfied"])
            command("network", "online")
            self.assertEqual(added(), all_of("satisfied", "main", "other", "late", "unreferenced"))
            command("lifecycle", "terminate")

    def test_running_minimal_app_tap_and_type(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-input-") as scratch:
            package = self.make_package(scratch)
            source = package / "Sources/MinimalApp/main.swift"
            source.write_text(source.read_text() + """
class TapView: UIView {}
// Red is how long the finger was down, in tens of seconds; green says a timer of 1 s fired meanwhile.
class HoldView: UIView {
    var began: TimeInterval = 0
    var timer: Timer?
    var fired = false
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        began = touches.first!.timestamp
        fired = false
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.fired = true }
        }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        timer?.invalidate()
        backgroundColor = UIColor(red: CGFloat(touches.first!.timestamp - began) / 10,
                                  green: fired ? 1 : 0, blue: 0, alpha: 1)
    }
}
class InputAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let field = UITextField(frame: CGRect(x: 10, y: 90, width: 100, height: 40))
    let target = TapView(frame: CGRect(x: 10, y: 20, width: 100, height: 40))
    var taps = 0
    @objc func tapped() {
        taps += 1
        target.backgroundColor = UIColor(red: CGFloat(taps) / 10, green: 0, blue: 0, alpha: 1)
        _ = field.becomeFirstResponder()
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        target.backgroundColor = .black
        target.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
        controller.view.addSubview(target)
        controller.view.addSubview(TapView(frame: CGRect(x: 200, y: 20, width: 100, height: 40)))
        controller.view.addSubview(field)
        let hold = HoldView(frame: CGRect(x: 200, y: 150, width: 100, height: 40))
        hold.backgroundColor = .black
        controller.view.addSubview(hold)
        let secondField = UITextField(frame: CGRect(x: 10, y: 150, width: 100, height: 40))
        secondField.text = "second"
        controller.view.addSubview(secondField)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(InputAppDelegate.self))
""")

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                if status:
                    self.assertEqual(result.stdout, "")
                return json.loads(result.stdout if status == 0 else result.stderr) if status != 2 else result.stderr

            def find_target(node):
                if node["rootFrame"] == [10, 20, 100, 40]:
                    return [node]
                return [match for child in node["children"] for match in find_target(child)]

            def red_component():
                matches = find_target(command("tree"))
                self.assertEqual(len(matches), 1)
                return matches[0]["backgroundColor"][0]

            command("build")
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                self.assertEqual(red_component(), 0)
                command("type", "unfocused", status=1)
                command("tap", "60,40")
                self.assertAlmostEqual(red_component(), 0.1)
                ambiguous = command("tap", "type=TapView", status=1)
                self.assertIn("multiple matches", ambiguous["error"]["message"])
                self.assertAlmostEqual(red_component(), 0.1)
                for options, message in (
                    (("--count", "2"), "unimplemented API reached: nashi tap --count (multi-tap delivery)"),
                ):
                    with self.subTest(options=options):
                        error = command("tap", "type=TapView", "--nth", "1", *options, status=4)
                        self.assertEqual(error["error"], {"code": 4, "message": message})
                        self.assertAlmostEqual(red_component(), 0.1)
                command("tap", "type=TapView", "--nth", "1", "--count", "1", "--session", session)
                self.assertAlmostEqual(red_component(), 0.2)
                command("tap", "type=TapView", "--nth", "1", "--session", session)
                self.assertAlmostEqual(red_component(), 0.3)
                error = command("type", "rejected", "--into", 'text="second"', "--submit", status=4)
                self.assertEqual(error["error"], {"code": 4, "message": "unimplemented API reached: nashi type --submit (return-key delivery)"})
                command("type", "café")
                # Text selectors observe the field's actual text through the input tree.
                command("tap", 'text="café"')
                command("type", "!", "--into", 'text="second"')
                command("tap", 'text="second!"')
                command("type", "rejected", "--into", "type=TapView", "--nth", "1", status=1)
                command("tap", 'text="second!"')
                command("tap", 'text="café"')
                command("tap", "type=MissingView", status=1)
                command("tap", "type=TapView", "--nth", "3", status=1)
                command("tap", "type=TapView", "--count", "0", status=2)
                def held(node):
                    if node["rootFrame"] == [200, 150, 100, 40]:
                        return [node["backgroundColor"][:2]]
                    return [match for child in node["children"] for match in held(child)]

                command("clock", "mode", "manual")
                for seconds, fired in (("1.5", 1), ("0.5", 0), ("3", 1)):
                    with self.subTest(held=seconds):
                        command("tap", "250,170", "--long", seconds)
                        ((red, green),) = held(command("tree"))
                        self.assertAlmostEqual(red, float(seconds) / 10, places=3)
                        self.assertEqual(green, fired)
                command("tap", "250,9000", "--long", "1", status=1)
                command("tap", "250,170", "--long", "1e8", status=1)
                command("clock", "mode", "settled")
                for invalid in ("nan", "inf", "-inf", "0", "-1", "1e309"):
                    with self.subTest(duration=invalid):
                        command("tap", "60,40", "--long=" + invalid, status=2)
                        self.assertAlmostEqual(red_component(), 0.3)
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_searchable_session_typing(self):
        with tempfile.TemporaryDirectory(prefix="nashi-search-input-") as scratch:
            package = self.make_package(scratch)
            source = package / "Sources/MinimalApp/main.swift"
            source.write_text(r"""// SPDX-License-Identifier: Apache-2.0
import Foundation
import Glibc
import UIKit
import SwiftUI

@MainActor final class Journal {
    static let shared = Journal()
    var dismiss: DismissSearchAction?
}

struct Results: View {
    let query: String
    @Environment(\.isSearching) var searching
    @Environment(\.dismissSearch) var dismiss

    var body: some View {
        let matches = ["Apple", "Apricot", "Cherry"].filter {
            query.isEmpty || $0.lowercased().contains(query.lowercased())
        }
        Journal.shared.dismiss = dismiss
        let reading = "search-state:\(searching)|\(query)|\(matches.joined(separator: ","))\n"
        _ = reading.withCString { Glibc.write(1, $0, reading.utf8.count) }
        return List {
            ForEach(matches, id: \.self) { Text($0) }
        }
    }
}

struct Root: View {
    @State var query = ""
    var body: some View {
        NavigationStack {
            Results(query: query).navigationTitle("Fruit").searchable(text: $query)
        }
    }
}

class DismissTarget: UIView {}
class SearchAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    @objc func dismissSearch() {
        func fields(in view: UIView) -> [UISearchTextField] {
            (view as? UISearchTextField).map { [$0] } ?? view.subviews.flatMap { fields(in: $0) }
        }
        if let window, let field = fields(in: window).first {
            let reading = "search-field:\(field.text ?? "")|\(field.isFirstResponder)\n"
            _ = reading.withCString { Glibc.write(1, $0, reading.utf8.count) }
        }
        Journal.shared.dismiss?()
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        let target = DismissTarget(frame: CGRect(x: 10, y: 20, width: 100, height: 30))
        target.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissSearch)))
        window.addSubview(target)
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(SearchAppDelegate.self))
""")
            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return json.loads(result.stdout) if status == 0 else None

            command("build")
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            log = package / ".nashi/sessions" / session / "output.log"

            def state():
                command("tree")
                readings = [line for line in log.read_text().splitlines() if line.startswith("search-state:")]
                self.assertTrue(readings)
                return readings[-1]

            def labeled(node, label):
                own = [node["accessibility"]["traits"]] if node.get("accessibility", {}).get("label") == label else []
                return own + [traits for child in node["children"] for traits in labeled(child, label)]

            def fields(node):
                entry = node.get("accessibility", {})
                own = [(entry["value"], entry["traits"], entry["frame"] == node["rootFrame"])] \
                    if entry.get("traits", 0) & 1024 else []
                return own + [field for child in node["children"] for field in fields(child)]

            try:
                self.assertEqual(state(), "search-state:false||Apple,Apricot,Cherry")
                launched = command("tree")
                # The field's entry, then the prompt's label (AccessibilityBasics memo, "Search fields").
                self.assertEqual(labeled(launched, "Search"), [263168, 64])
                self.assertEqual(fields(launched), [("Search", 263168, True)])
                command("tap", "type=NavigationSearchFieldContent")
                focused = state()
                command("type", "ap")
                self.assertEqual(focused, "search-state:true||Apple,Apricot,Cherry")
                self.assertEqual(state(), "search-state:true|ap|Apple,Apricot")
                searching = command("tree")
                self.assertEqual(labeled(searching, "ap"), [])
                self.assertEqual(labeled(searching, "Search"), [2360320])
                self.assertEqual(fields(searching), [("ap", 2360320, True)])
                command("tap", "type=DismissTarget")
                self.assertEqual(state(), "search-state:false||Apple,Apricot,Cherry")
                self.assertIn("search-field:ap|true", log.read_text().splitlines())
                command("tap", "type=DismissTarget")
                self.assertIn("search-field:|false", log.read_text().splitlines())
                command("type", "z", status=1)
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_keyboard_safe_area(self):
        with tempfile.TemporaryDirectory(prefix="nashi-keyboard-area-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(r"""// SPDX-License-Identifier: Apache-2.0
import Foundation
import Glibc
import UIKit
import SwiftUI

struct Span: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            let _ = report("span:\(name)|\(Int(frame.minY))|\(Int(frame.maxY))|\(Int(proxy.safeAreaInsets.bottom))")
            Color.clear
        }
    }
}

@MainActor func report(_ line: String) {
    let reading = line + "\n"
    _ = reading.withCString { Glibc.write(1, $0, reading.utf8.count) }
}

struct Root: View {
    @State var query = ""
    var body: some View {
        NavigationStack {
            List { Text("Fig") }.navigationTitle("Grove").searchable(text: $query)
        }
        .overlay(Span(name: "plain"))
        .overlay(Span(name: "keyboard").ignoresSafeArea(.keyboard))
        .overlay(Span(name: "container").ignoresSafeArea(.container))
        .overlay(Span(name: "all").ignoresSafeArea())
        .overlay(Span(name: "outerKeyboard").ignoresSafeArea(.container).ignoresSafeArea(.keyboard))
        .overlay(Span(name: "outerContainer").ignoresSafeArea(.keyboard).ignoresSafeArea(.container))
        .overlay(Span(name: "fixed").frame(height: 10).ignoresSafeArea(), alignment: .bottom)
        .overlay(Span(name: "fixedKeyboard").frame(height: 10).ignoresSafeArea(.keyboard), alignment: .bottom)
    }
}

class ResignTarget: UIView {}
class RemoveTarget: UIView {}
class GroveDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let field = UITextField(frame: CGRect(x: 120, y: 4, width: 200, height: 30))
    @objc func resign() {
        func focused(in view: UIView) -> UIView? {
            view.isFirstResponder ? view : view.subviews.lazy.compactMap { focused(in: $0) }.first
        }
        if let window { _ = focused(in: window)?.resignFirstResponder() }
    }
    @objc func remove() { field.removeFromSuperview() }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        let resignTarget = ResignTarget(frame: CGRect(x: 4, y: 4, width: 40, height: 20))
        resignTarget.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(resign)))
        let removeTarget = RemoveTarget(frame: CGRect(x: 60, y: 4, width: 40, height: 20))
        removeTarget.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(remove)))
        window.addSubview(resignTarget)
        window.addSubview(removeTarget)
        window.addSubview(field)
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(GroveDelegate.self))
""")

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = command("run")["session"]
            directory = package / ".nashi/sessions" / session
            pid = int((directory / "pid").read_text())

            def spans():
                command("tree")
                latest = {}
                for line in (directory / "output.log").read_text().splitlines():
                    if line.startswith("span:"):
                        name, *values = line[len("span:"):].split("|")
                        latest[name] = [int(value) for value in values]
                return latest

            # Top, bottom and bottom inset of each reader on the 402 by 874 point screen.
            resting = {"plain": [62, 840, 34], "keyboard": [62, 840, 34], "container": [0, 874, 0],
                       "all": [0, 874, 0], "outerKeyboard": [0, 874, 0], "outerContainer": [0, 874, 0],
                       "fixed": [830, 840, 34], "fixedKeyboard": [830, 840, 34]}
            raised = {"plain": [62, 539, 335], "keyboard": [62, 840, 34], "container": [0, 539, 335],
                      "all": [0, 874, 0], "outerKeyboard": [0, 840, 34], "outerContainer": [0, 840, 34],
                      "fixed": [529, 539, 335], "fixedKeyboard": [529, 539, 335]}
            try:
                self.assertEqual(spans(), resting)
                command("tap", "type=UITextField")
                self.assertEqual(spans(), raised)
                command("tap", "type=ResignTarget")
                self.assertEqual(spans(), resting)
                command("tap", "type=NavigationSearchFieldContent")
                self.assertEqual(spans(), raised)
                command("tap", "type=ResignTarget")
                self.assertEqual(spans(), resting)
                command("tap", "type=UITextField")
                self.assertEqual(spans(), raised)
                command("tap", "type=RemoveTarget")
                self.assertEqual(spans(), resting)
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_presented_search_layout(self):
        with tempfile.TemporaryDirectory(prefix="nashi-search-presented-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(r"""// SPDX-License-Identifier: Apache-2.0
import Foundation
import Glibc
import UIKit
import SwiftUI

struct Root: View {
    @State var query = ""
    var body: some View {
        NavigationStack {
            List(["Plum", "Quince", "Medlar"].filter { query.isEmpty || $0.contains(query) }, id: \.self) {
                Text($0)
            }
            .navigationTitle("Orchard")
            .searchable(text: $query)
            .toolbar { ToolbarItem { Button(action: {}, label: { Text("Sort") }) } }
        }
    }
}

class ReportTarget: UIView {}
class OrchardDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    @objc func report() {
        func fields(in view: UIView) -> [UISearchTextField] {
            (view as? UISearchTextField).map { [$0] } ?? view.subviews.flatMap { fields(in: $0) }
        }
        guard let window, let field = fields(in: window).first else { return }
        // The darkest opaque color of the text the field's label draws: black for a query, gray for the prompt.
        var darkest: UInt8?
        for case let label as UILabel in field.subviews {
            guard let contents = label.layer.contents else { continue }
            let image = contents as! CGImage
            let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                    bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
            for i in 0..<image.width * image.height where bytes[i * 4 + 3] == 255 {
                darkest = min(darkest ?? 255, bytes[i * 4])
            }
        }
        let drawn = darkest.map { $0 == 0 ? "query" : (112...114).contains($0) ? "prompt" : "other \\($0)" } ?? "none"
        let reading = "report:\(field.text ?? "")|\(field.isFirstResponder)|\(drawn)\n"
        _ = reading.withCString { Glibc.write(1, $0, reading.utf8.count) }
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        let target = ReportTarget(frame: CGRect(x: 4, y: 4, width: 40, height: 20))
        target.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(report)))
        window.addSubview(target)
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(OrchardDelegate.self))
""")

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = command("run")["session"]
            directory = package / ".nashi/sessions" / session
            pid = int((directory / "pid").read_text())

            def nodes(node, shown=1.0):
                yield node, shown
                below = 0.0 if node["isHidden"] else shown * node["alpha"]
                for child in node["children"]:
                    yield from nodes(child, below)

            def rounded(node):
                return [round(value, 1) for value in node["rootFrame"]]

            hidden_images = []

            def observe():
                tree = command("tree")
                all_nodes = list(nodes(tree))
                hidden_images[:] = [
                    [round(value, 3) for value in node["frame"] + node["layer"]["position"]]
                    for node, _ in all_nodes if node["class"] == "UIImageView" and rounded(node) == hidden_image]
                rows = [(rounded(node), shown > 0) for node, shown in all_nodes
                        if node["class"] == "UIView" and node["backgroundColor"] == [1.0, 1.0, 1.0, 1.0]
                        and round(node["rootFrame"][2]) == 370]
                titles = [node["text"]["string"] for node, shown in all_nodes
                          if node["class"] == "UILabel" and node["text"]["string"] == "Orchard"]
                frames = [rounded(node) for node, shown in all_nodes if shown > 0]
                # Every node, hidden ones included: class, frame, seen through its ancestors, own isHidden.
                every = [(node["class"], rounded(node), shown > 0, node["isHidden"]) for node, shown in all_nodes]
                return rows, titles, frames, every

            def framed(every, frame):
                return [(kind, seen, hidden) for kind, other, seen, hidden in every if other == frame]

            bar_frame, item_frame = [0.0, 62.0, 402.0, 54.0], [338.7, 73.8, 31.3, 20.3]
            upper_material = [0.0, 0.0, 402.0, 170.8]
            hidden_bar, hidden_button = [16.0, 874.0, 370.0, 54.0], [341.0, 879.0, 45.0, 45.0]
            hidden_image = [352.3, 890.7, 22.3, 21.0]
            selection_bar, selection_knob = [58.3, 484.0, 2.0, 0.0], [51.1, 470.5, 16.5, 16.5]

            def assert_resting(every):
                for frame in (bar_frame, item_frame, upper_material):
                    self.assertTrue(framed(every, frame), frame)
                for frame in (hidden_bar, hidden_button, hidden_image, selection_bar, selection_knob):
                    self.assertEqual(framed(every, frame), [], frame)
                self.assertFalse([frame for _, frame, _, _ in every if frame[1:] == [517.0, 0.0, 0.0]])

            def assert_presented(every, caret):
                for frame in (bar_frame, item_frame, upper_material):
                    self.assertEqual(framed(every, frame), [], frame)
                # The compact magnifier.
                self.assertEqual(framed(every, [30.0, 493.3, 20.3, 18.7]), [("UIImageView", True, False)])
                self.assertEqual(framed(every, hidden_bar), [("<private>", True, True)])
                self.assertEqual(framed(every, hidden_button), [("UIView", False, False)])
                self.assertEqual(framed(every, hidden_image), [("UIImageView", False, False)])
                # Its frame, then its layer position, which is not the frame's centre.
                self.assertEqual(hidden_images, [[11.333, 11.667, 22.333, 21.0, 11.167, 10.5]])
                self.assertEqual(framed(every, selection_bar), [("UIView", False, False)] * 2)
                self.assertEqual(framed(every, selection_knob), [("UIView", False, False)] * 2)
                self.assertEqual(framed(every, [round(caret + 1, 1), 517.0, 0.0, 0.0]),
                                 [("UIView", True, False), ("UIView", True, True)])

            def carets(frames):
                return [frame[0] for frame in frames if frame[1:] == [492.0, 2.0, 22.0]]

            try:
                rows, titles, frames, every = observe()
                self.assertEqual(sorted(rows), [([16.0, 168.0, 370.0, 52.0], True), ([16.0, 220.0, 370.0, 52.0], True),
                                        ([16.0, 272.0, 370.0, 52.0], True)])
                self.assertEqual(titles, ["Orchard", "Orchard"])
                self.assertNotIn([17.0, 484.0, 308.0, 38.0], frames)
                assert_resting(every)
                self.assertEqual(framed(every, [46.0, 812.0, 20.7, 19.3]), [("UIImageView", True, False)])

                # The tap alone presents search, before any text changes.
                command("tap", "117,822")
                rows, titles, frames, every = observe()
                self.assertEqual(carets(frames), [58.3])
                assert_presented(every, 58.3)

                command("type", "Med")
                rows, titles, frames, every = observe()
                self.assertEqual([row for row in rows if row[1]], [([16.0, 97.0, 370.0, 52.0], True)])
                self.assertEqual(sorted(row for row in rows if not row[1]),
                                 [([16.0, 97.0, 370.0, 52.0], False), ([16.0, 149.0, 370.0, 52.0], False)])
                self.assertEqual(titles, [])
                # The close image, the clear image and the material under the field.
                self.assertIn([354.7, 492.7, 22.7, 21.3], frames)
                self.assertIn([290.7, 493.7, 19.7, 19.0], frames)
                self.assertIn([0.0, 414.2, 402.0, 189.6], frames)
                self.assertEqual(len(carets(frames)), 1)
                self.assertGreater(carets(frames)[0], 58.3)
                self.assertLess(carets(frames)[0], 120)
                assert_presented(every, carets(frames)[0])
                command("tap", "24,14")
                command("tree")  # answered once the tap has been handled
                self.assertIn("report:Med|true|query", (directory / "output.log").read_text().splitlines())

                command("tap", "366,503")
                rows, titles, frames, every = observe()
                assert_resting(every)
                self.assertEqual(sorted(rows), [([16.0, 168.0, 370.0, 52.0], True), ([16.0, 220.0, 370.0, 52.0], True),
                                        ([16.0, 272.0, 370.0, 52.0], True)])
                self.assertEqual(titles, ["Orchard", "Orchard"])
                self.assertNotIn([354.7, 492.7, 22.7, 21.3], frames)
                command("tap", "24,14")
                command("tree")  # answered once the tap has been handled
                self.assertIn("report:|false|prompt", (directory / "output.log").read_text().splitlines())
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_presented_search_returns_after_a_push(self):
        with tempfile.TemporaryDirectory(prefix="nashi-search-push-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(r"""// SPDX-License-Identifier: Apache-2.0
import Foundation
import Glibc
import UIKit
import SwiftUI

struct Root: View {
    @State var query = ""
    var body: some View {
        NavigationStack {
            List(["Plum", "Quince", "Medlar"].filter { query.isEmpty || $0.contains(query) }, id: \.self) { name in
                NavigationLink(value: name) { Text(name) }
            }
            .navigationDestination(for: String.self) { name in
                List { Text("stone") }.navigationTitle("Kind " + name)
            }
            .navigationTitle("Orchard")
            .searchable(text: $query)
        }
    }
}

class ReportTarget: UIView {}
class OrchardDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    @objc func report() {
        func fields(in view: UIView) -> [UISearchTextField] {
            (view as? UISearchTextField).map { [$0] } ?? view.subviews.flatMap { fields(in: $0) }
        }
        guard let window else { return }
        var reading = "report:absent\n"
        if let field = fields(in: window).first {
            // The clear button is the one plain subview that holds an image view.
            let clear = field.subviews.firstIndex { !($0 is UILabel) && $0.subviews.count == 1 && $0.subviews[0] is UIImageView }
            reading = "report:\(field.text ?? "")|\(field.isFirstResponder)|\(clear == 0)\n"
        }
        _ = reading.withCString { Glibc.write(1, $0, reading.utf8.count) }
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        let target = ReportTarget(frame: CGRect(x: 100, y: 4, width: 40, height: 20))
        target.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(report)))
        window.addSubview(target)
        return true
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(OrchardDelegate.self))
""")

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = command("run")["session"]
            directory = package / ".nashi/sessions" / session
            pid = int((directory / "pid").read_text())

            def nodes(node):
                yield node
                for child in node["children"]:
                    yield from nodes(child)

            def titles(tree):
                return {node["text"]["string"]: node["accessibility"]["traits"] for node in nodes(tree)
                        if node["class"] == "UILabel" and node["text"]["pointSize"] == 34}

            def report():
                command("tree")
                command("tap", "type=ReportTarget")
                command("tree")
                return [line for line in (directory / "output.log").read_text().splitlines()
                        if line.startswith("report:")][-1]

            try:
                # A root's scrolling title is a header alone.
                self.assertEqual(titles(command("tree")), {"Orchard": 65536})
                command("tap", "type=NavigationSearchFieldContent")
                command("tree")
                command("type", "u")
                self.assertEqual(report(), "report:u|true|false")
                rows = [node["rootFrame"] for node in nodes(command("tree"))
                        if node["class"] == "UIView" and node["backgroundColor"] == [1.0, 1.0, 1.0, 1.0]
                        and round(node["rootFrame"][2]) == 370]
                # The filtered row keeps its cell, hidden, so the first row is still Plum.
                self.assertEqual(rows[0][1], 97.0, rows)
                # A link in a list takes a tap on its label.
                command("tap", f"{rows[0][0] + 20},{rows[0][1] + rows[0][3] / 2}")
                # A pushed screen's scrolling title is static text too, and it has no search field.
                self.assertEqual(titles(command("tree")), {"Kind Plum": 65536 | 64})
                self.assertEqual(report(), "report:absent")
                command("tap", "38,84")
                # The search is presented again, its field focused, the clear button lowest.
                self.assertEqual(titles(command("tree")), {})
                self.assertEqual(report(), "report:u|true|true")
                command("type", "m")
                self.assertEqual(report(), "report:um|true|true")
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_running_app_tree_matches_oracle(self):
        fixture = HERE / "fixtures/001797679586372-f1a257b6.json"
        comparator = runpy.run_path(str(REPOSITORY / "tools/comparator/compare.py"))
        oracle = comparator["loads"](fixture.read_text())
        self.assertEqual(oracle["id"], fixture.stem)
        self.assertEqual(oracle["kind"], "app-tree")
        self.assertEqual(oracle["schema"], 1)
        self.assertTrue(oracle["ok"])
        self.assertEqual(oracle["exit"], 0)
        source = runpy.run_path(str(REPOSITORY / "harness/tests/test_oracle_app_tree.py"))["app_source"]()
        self.assertEqual(hashlib.sha256(source.encode()).hexdigest(), oracle["source_sha256"])
        with tempfile.TemporaryDirectory(prefix="nashi-app-tree-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(source)

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("build")
            session = json.loads(command("run"))["session"]
            directory = package / ".nashi/sessions" / session
            pid = int((directory / "pid").read_text())
            try:
                for arguments in (("tree",), ("tree", "--session", session)):
                    actual = comparator["loads"](command(*arguments))
                    differences = []
                    pixel = comparator["absolute"](comparator["CONTEXT"].divide(
                        comparator["Decimal"](1), comparator["DEFAULT_SCALE"]))
                    comparator["compare_snapshot"](oracle["tree"], actual, "tree", differences, pixel)
                    self.assertEqual(differences, [])
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_session_tree_accessibility_entry(self):
        source = """// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let target = UIView(frame: CGRect(x: 20, y: 40, width: 100, height: 50))
    let label = UILabel(frame: CGRect(x: 20, y: 210, width: 100, height: 50))

    @objc func deactivate() {
        target.isAccessibilityElement = false
        label.accessibilityLabel = nil
        label.accessibilityTraits = .none
        label.accessibilityFrame = .zero
    }

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        target.isAccessibilityElement = true
        target.accessibilityLabel = "Account \\"name\\""
        target.accessibilityValue = "Ready"
        target.accessibilityTraits = UIAccessibilityTraits(rawValue: (1 << 54) | 1)
        target.accessibilityFrame = CGRect(x: 7.5, y: 12, width: 80, height: 30)
        target.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(deactivate)))
        controller.view.addSubview(target)
        controller.view.backgroundColor = .white
        let plain = UIView(frame: CGRect(x: 20, y: 150, width: 100, height: 50))
        controller.view.addSubview(plain)
        label.text = "Account"
        controller.view.addSubview(label)
        let bar = UINavigationBar(frame: CGRect(x: 0, y: 300, width: 402, height: 44))
        bar.setItems([UINavigationItem(title: "Library")], animated: false)
        controller.view.addSubview(bar)
        let pushed = UINavigationBar(frame: CGRect(x: 0, y: 400, width: 402, height: 44))
        let source = UINavigationItem(title: "Source")
        source.backButtonTitle = "Back source"
        pushed.setItems([source, UINavigationItem(title: "Detail")], animated: false)
        controller.view.addSubview(pushed)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        bar.layoutIfNeeded()
        func titleLabels(_ view: UIView) -> [UILabel] {
            let own = (view as? UILabel).map { [$0] } ?? []
            return own + view.subviews.flatMap(titleLabels)
        }
        let titles = titleLabels(bar)
        precondition(titles.count == 1 && titles[0].text == "Library")
        let search = UISearchTextField(frame: CGRect(x: 20, y: 500, width: 200, height: 36))
        controller.view.addSubview(search)
        precondition(search.isAccessibilityElement && search.accessibilityLabel == "Search")
        precondition(search.accessibilityValue == nil && search.accessibilityTraits.rawValue == 263168)
        precondition(search.accessibilityFrame == search.frame)
        search.placeholder = "Fruit"
        precondition(search.accessibilityValue == "Fruit")
        search.text = "fig"
        precondition(search.accessibilityValue == "fig" && search.accessibilityTraits.rawValue == 263168)
        precondition(search.becomeFirstResponder() && search.accessibilityTraits.rawValue == 2360320)
        precondition(search.resignFirstResponder() && search.accessibilityTraits.rawValue == 263168)
        search.text = ""
        precondition(search.accessibilityValue == "Fruit")
        precondition(!plain.isAccessibilityElement && plain.accessibilityTraits == .none)
        precondition(plain.accessibilityLabel == nil && plain.accessibilityValue == nil)
        precondition(plain.accessibilityFrame == CGRect(x: 20, y: 150, width: 100, height: 50))
        precondition(label.isAccessibilityElement && label.accessibilityLabel == "Account")
        precondition(label.accessibilityTraits == .staticText && label.accessibilityValue == nil)
        precondition(UIView(frame: plain.frame).accessibilityFrame == .zero)
        let offset = UIWindow(frame: CGRect(x: 5, y: 7, width: 100, height: 100))
        let inside = UIView(frame: CGRect(x: 1, y: 2, width: 3, height: 4))
        offset.addSubview(inside)
        precondition(inside.accessibilityFrame == CGRect(x: 6, y: 9, width: 3, height: 4))
        precondition(offset.accessibilityFrame == offset.frame)
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-tree-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(source)

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def find_nodes(node, predicate):
                matches = [node] if predicate(node) else []
                for child in node["children"]:
                    matches.extend(find_nodes(child, predicate))
                return matches

            def target_node(session):
                matches = find_nodes(json.loads(command("tree", "--session", session)),
                                     lambda node: node["rootFrame"] == [20, 40, 100, 50])
                self.assertEqual(len(matches), 1)
                return matches[0]

            command("build")
            session = json.loads(command("run"))["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                self.assertEqual(target_node(session)["accessibility"], {
                    "label": 'Account "name"', "value": "Ready",
                    "traits": (1 << 54) | 1, "frame": [7.5, 12, 80, 30],
                })
                tree = json.loads(command("tree", "--session", session))
                plain = find_nodes(tree, lambda node: node["rootFrame"] == [20, 150, 100, 50])
                self.assertEqual(len(plain), 1)
                self.assertNotIn("accessibility", plain[0])
                label = find_nodes(tree, lambda node: node.get("text", {}).get("string") == "Account")
                self.assertEqual(len(label), 1)
                self.assertEqual(label[0]["accessibility"], {
                    "label": "Account", "value": None,
                    "traits": 64, "frame": label[0]["rootFrame"],
                })
                back = find_nodes(tree, lambda node: node.get("text", {}).get("string") == "Back source")
                self.assertEqual(len(back), 1)
                self.assertEqual(back[0]["accessibility"]["label"], "Back source")
                self.assertEqual(back[0]["accessibility"]["traits"], 64)
                # The back button's title shows in the picture, dark on the light ground.
                image = Path(scratch) / "back-title.png"
                command("screenshot", "--session", session, "-o", str(image))
                pixel = png_pixels(image.read_bytes())
                x, y, width, height = back[0]["rootFrame"]
                colors = [pixel(column, row) for row in range(round(y * 3), round((y + height) * 3))
                          for column in range(round(x * 3), round((x + width) * 3))]
                self.assertGreater(sum(max(color) < 60 for color in colors), 20)
                self.assertGreater(sum(min(color) > 230 for color in colors), len(colors) // 2)
                title = find_nodes(tree, lambda node: node.get("text", {}).get("string") == "Library")
                self.assertEqual(len(title), 1)
                self.assertEqual(title[0]["accessibility"], {
                    "label": "Library", "value": None,
                    "traits": 65536, "frame": title[0]["rootFrame"],
                })
                command("tap", "50,60", "--session", session)
                self.assertNotIn("accessibility", target_node(session))
                tree = json.loads(command("tree", "--session", session))
                label = find_nodes(tree, lambda node: node.get("text", {}).get("string") == "Account")
                self.assertEqual(len(label), 1)
                self.assertEqual(label[0]["accessibility"], {
                    "label": None, "value": None, "traits": 0, "frame": [0, 0, 0, 0],
                })
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_session_tree_faded_hosted_controls(self):
        source = """// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

struct Panel: View {
    var body: some View {
        VStack {
            Toggle(isOn: .constant(true)) { EmptyView() }
            Picker("Choice", selection: .constant(2)) {
                Text("One").tag(1)
                Text("Two").tag(2)
            }.pickerStyle(.segmented)
        }.frame(width: 201).opacity(0)
    }
}

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Panel())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""
        with tempfile.TemporaryDirectory(prefix="nashi-faded-controls-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(source)

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def paths(node, above=()):
                yield node, above
                for child in node["children"]:
                    yield from paths(child, (*above, node))

            command("build")
            session = json.loads(command("run"))["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                tree = json.loads(command("tree", "--session", session))
                controls = {node["class"]: (node, above) for node, above in paths(tree)
                            if node["class"] in ("UISwitch", "UISegmentedControl")}
                self.assertEqual(sorted(controls), ["UISegmentedControl", "UISwitch"])
                for node, above in controls.values():
                    self.assertEqual(node["alpha"], 1)
                    self.assertEqual([above[-1]["class"], above[-1]["alpha"]], ["<private>", 0])
                    self.assertEqual([view["alpha"] for view in above[:-1]], [1] * (len(above) - 1))
                picker = controls["UISegmentedControl"][0]
                x, y, width, height = picker["rootFrame"]
                self.assertEqual((width, height), (201, 32))
                self.assertEqual(picker["accessibilityElements"], [
                    {"label": "One", "value": "", "traits": 1, "frame": [x, y, 100, 32]},
                    {"label": "Two", "value": "", "traits": 9, "frame": [x + 100, y, 101, 32]},
                ])
                self.assertNotIn("accessibilityElements", controls["UISwitch"][0])
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_session_tree_public_form_controls(self):
        source = """// SPDX-License-Identifier: Apache-2.0
import UIKit

final class PrivateContainer: UIView {}
final class PrivateSwitch: UISwitch {}

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let container = PrivateContainer(frame: window.bounds)
        window.addSubview(container)
        let controls: [UIView] = [UISwitch(frame: CGRect(x: 20, y: 40, width: 63, height: 28)),
                                  UISegmentedControl(frame: CGRect(x: 20, y: 80, width: 100, height: 32)),
                                  UISlider(frame: CGRect(x: 20, y: 120, width: 100, height: 31)),
                                  PrivateSwitch(frame: CGRect(x: 20, y: 160, width: 63, height: 28))]
        for control in controls {
            control.addSubview(UIView(frame: control.bounds))
            container.addSubview(control)
        }
        let image = UIImageView(frame: CGRect(x: 20, y: 200, width: 100, height: 30))
        let empty = UILabel(frame: CGRect(x: 20, y: 240, width: 100, height: 24))
        empty.text = ""
        container.addSubview(image)
        container.addSubview(empty)
        let slider = controls[2] as! UISlider
        slider.value = 0.25
        precondition(slider.accessibilityValue == "25%")
        slider.minimumValue = 1
        precondition(slider.accessibilityValue == nil)
        slider.minimumValue = -1
        slider.value = 0
        precondition(slider.accessibilityValue == "50%")
        (controls[3] as! UISwitch).isOn = true
        precondition(image.accessibilityTraits == .image && image.accessibilityLabel == nil)
        precondition(empty.accessibilityTraits == .staticText && empty.accessibilityLabel == "")
        precondition(controls[1].accessibilityTraits == .none && controls[1].accessibilityLabel == nil)
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""
        with tempfile.TemporaryDirectory(prefix="nashi-form-control-tree-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(source)

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("build")
            session = json.loads(command("run"))["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                tree = json.loads(command("tree", "--session", session))
                self.assertEqual(len(tree["children"]), 1)
                container = tree["children"][0]
                self.assertEqual(container["class"], "<private>")
                self.assertEqual(len(container["children"]), 6)
                controls = container["children"][:4]
                image, empty = container["children"][4:]
                self.assertEqual(image["class"], "UIImageView")
                self.assertEqual(empty["class"], "UILabel")
                self.assertEqual(empty["text"]["string"], "")
                for node in [controls[1], image, empty]:
                    self.assertNotIn("accessibility", node)
                for node, value, traits in ((controls[0], "0", (1 << 53) | 1), (controls[2], "50%", 4096),
                                            (controls[3], "1", (1 << 53) | 1)):
                    self.assertEqual(node["accessibility"], {
                        "label": None, "value": value, "traits": traits, "frame": node["rootFrame"],
                    })
                    self.assertNotIn("accessibility", node["children"][0])
                self.assertEqual([node["class"] for node in controls],
                                 ["UISwitch", "UISegmentedControl", "UISlider", "<private>"])
                self.assertEqual([node["rootFrame"] for node in controls],
                                 [[20, 40, 63, 28], [20, 80, 100, 32], [20, 120, 100, 31], [20, 160, 63, 28]])
                self.assertEqual([[child["class"] for child in node["children"]] for node in controls],
                                 [["UIView"], ["UIView"], ["UIView"], ["UIView"]])
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_session_tree_hosted_slider_has_no_accessibility_entry(self):
        source = """// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI

struct Root: View {
    @State var level = 0.25
    @State var on = true
    var body: some View {
        VStack {
            Slider(value: $level, in: 0...1)
            Toggle(isOn: $on) { Text("Switch") }
        }
    }
}

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        self.window = window
        window.makeKeyAndVisible()
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""
        with tempfile.TemporaryDirectory(prefix="nashi-hosted-slider-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(source)

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            def classed(node, name):
                own = [node] if node["class"] == name else []
                return own + [found for child in node["children"] for found in classed(child, name)]

            command("build")
            session = command("run")["session"]
            pid = int((package / ".nashi/sessions" / session / "pid").read_text())
            try:
                tree = command("tree", "--session", session)
                sliders, switches = classed(tree, "UISlider"), classed(tree, "UISwitch")
                self.assertEqual((len(sliders), len(switches)), (1, 1))
                self.assertNotIn("accessibility", sliders[0])
                self.assertEqual(switches[0]["accessibility"]["value"], "1")
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_session_tree_non_finite_fields(self):
        source = """// SPDX-License-Identifier: Apache-2.0
import UIKit
import QuartzCore

final class NestedView: UIView {}

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        let window = UIWindow(frame: frame)
        self.window = window
        window.tintColor = .black
        window.addSubview(UIView(frame: frame))
        let parent = UIView(frame: frame)
        window.addSubview(parent)
        let nested = NestedView(frame: frame)
        parent.addSubview(nested)
        let descendant = UILabel(frame: frame)
        descendant.text = "café \\\"quoted\\\""
        descendant.font = .systemFont(ofSize: 13.5)
        nested.addSubview(descendant)
        nested.addSubview(UILabel(frame: frame))
        window.makeKeyAndVisible()
        switch CommandLine.arguments.last {
        case "frame": nested.layer.position.x = .infinity
        case "bounds": nested.layer.bounds.origin.x = -.infinity
        case "transform": nested.layer.transform.m11 = .nan
        case "alpha": nested.alpha = -.infinity
        case "cornerRadius": nested.layer.cornerRadius = .nan
        case "finite": break
        default: fatalError("missing field")
        }
        if CommandLine.arguments.last != "finite" { descendant.alpha = .nan }
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
"""
        with tempfile.TemporaryDirectory(prefix="nashi-non-finite-tree-") as scratch:
            package = self.make_package(scratch)
            (package / "Sources/MinimalApp/main.swift").write_text(source)

            def command(*args, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result

            command("build")
            for field, value in (("frame", "+Infinity"), ("bounds", "-Infinity"),
                                 ("transform", "NaN"), ("alpha", "-Infinity"),
                                 ("cornerRadius", "NaN"), ("finite", None)):
                with self.subTest(field=field, value=value):
                    session = command("run", "--arg", field).stdout.strip()
                    pid = int((package / ".nashi/sessions" / session / "pid").read_text())
                    try:
                        result = command("tree", "--session", session)
                        self.assertEqual(result.stderr, "")
                        tree = json.loads(result.stdout)
                        nested = tree["children"][1]["children"][0]
                        self.assertEqual(nested["class"], "<private>")
                        label, empty = nested["children"]
                        self.assertEqual(label["class"], "UILabel")
                        self.assertEqual(label["text"], {"string": 'café "quoted"', "pointSize": 13.5})
                        self.assertEqual(empty["text"], {"string": None, "pointSize": 17.0})
                        if field == "finite":
                            # The original tree's field order, floating-point literals and newlines.
                            def node(name, children=(), text="", entry=""):
                                # A new UILabel is clear (Tests/XcodeGenRecordingApp/recorded-trees.json).
                                background = "[0.0,0.0,0.0,0.0]" if name == "UILabel" else "null"
                                rect = "[0.0,0.0,20.0,20.0]"
                                matrix = "[1.0,0.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,0.0,1.0]"
                                return (f'{{"class":"{name}"{entry},"frame":{rect},"bounds":{rect},\n'
                                        f'"rootFrame":{rect},"isHidden":false,\n'
                                        f'"alpha":1.0,"backgroundColor":{background},\n'
                                        f'"tintColor":[0.0,0.0,0.0,1.0],{text}"layer":{{"position":[10.0,10.0],\n'
                                        f'"bounds":{rect},"transform":{matrix},"cornerRadius":0.0,\n'
                                        '"opacity":1.0},"children":[' + ",".join(children) + "]}")

                            title = node("UILabel", text='"text":{"string":' +
                                         json.dumps('café "quoted"', ensure_ascii=False) + ',"pointSize":13.5},',
                                         entry=',"accessibility":{"label":' +
                                         json.dumps('café "quoted"', ensure_ascii=False) +
                                         ',"value":null,"traits":64,"frame":[0.0,0.0,20.0,20.0]}')
                            nil_title = node("UILabel", text='"text":{"string":null,"pointSize":17.0},')
                            expected = node("UIWindow", [node("UIView"), node("UIView", [
                                node("<private>", [title, nil_title])])])
                            self.assertEqual(result.stdout, expected + "\n")
                        else:
                            fields = {"frame": nested["frame"][0], "bounds": nested["bounds"][0],
                                      "transform": nested["layer"]["transform"][0], "alpha": nested["alpha"],
                                      "cornerRadius": nested["layer"]["cornerRadius"]}
                            self.assertEqual(fields[field], value)
                            self.assertEqual(label["alpha"], "NaN")
                    finally:
                        os.kill(pid, signal.SIGTERM)

    def test_app_scenario_launch_matches_recorded_minimal_app(self):
        from contextlib import redirect_stdout
        import copy
        import io
        from unittest.mock import patch
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        fixture = HERE / "fixtures/001797679586372-f1a257b6.json"
        oracle = json.loads(fixture.read_text())
        source = runpy.run_path(str(REPOSITORY / "harness/tests/test_oracle_app_tree.py"))["app_source"]()
        self.assertEqual(hashlib.sha256(source.encode()).hexdigest(), oracle["source_sha256"])
        pin = json.loads((REPOSITORY / "oracle/ORACLE_ENV.json").read_text())
        locale = pin["locale"]
        language = locale.replace("-", "_").split("_")[0]
        source = "import Foundation\n" + source.replace(
            "    var window: UIWindow?", """    var window: UIWindow?
    @objc func tapped(_ recognizer: UITapGestureRecognizer) {
        recognizer.view?.backgroundColor = .blue
    }""").replace("        controller.view.addSubview(view)", """        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        controller.view.addSubview(view)""").replace("        let window = UIWindow", f"""        precondition(Array(CommandLine.arguments.dropFirst()) == ["-AppleLocale", {json.dumps(locale)}, "-AppleLanguages", {json.dumps(f'({language})')}])
        precondition(ProcessInfo.processInfo.environment["TZ"] == {json.dumps(pin['timezone'])})
        let window = UIWindow""")
        with tempfile.TemporaryDirectory(prefix="nashi-scenario-test-") as scratch, \
                patch.dict(os.environ, {"TZ": "Pacific/Honolulu"}):
            app = Path(scratch)
            package = self.make_package(scratch)
            package.rename(app / "src")
            (app / "src/Sources/MinimalApp/main.swift").write_text(source)
            (app / "fixtures").mkdir()
            (app / "fixtures/body.json").write_text("{}")
            manifest = {"version": 1, "project": "MinimalApp.xcodeproj", "target": "MinimalApp",
                        "fixtures": [{"method": "GET", "url": "https://example.invalid/",
                                      "file": "fixtures/body.json", "contentType": "application/json"}],
                        "steps": [{"id": "launch", "action": "launch",
                                   "wait": {"snapshot": {"fixtures": [], "changed": False}}},
                                  {"id": "tap", "action": "tap", "coordinate": [
                                      {"width": [100, 100], "height": [40, 40], "region": [0, 0, 1, 1]}],
                                   "wait": {"type": "any"}}]}
            data = json.dumps(manifest).encode()
            (app / "scenario.json").write_bytes(data)
            # Adapt the existing app-tree observation to a launch-only scenario envelope.
            report = {"result": 1, "schema": 1, "exit": 0, "ok": True,
                      "scenario_sha256": hashlib.sha256(data).hexdigest(),
                      "oracle_env_sha256": oracle["oracle_env_sha256"], "unmatched_requests": [],
                      "steps": [{"id": "launch", "waitHeldAtFirstReading": True, "tree": oracle["tree"]}]}
            recording = app / "recorded-trees.json"
            recording.write_text(json.dumps(report))
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(runner["replay"](app, 0), 0)
            self.assertEqual(output.getvalue(), "launch: PASS\n")
            with self.assertRaisesRegex(ValueError, "does not cover"):
                runner["replay"](app, None)
            # The tap expectation is a test prediction of the app's own gesture action.
            # Only the launch tree was observed on the oracle.
            tapped = copy.deepcopy(oracle["tree"])
            child = tapped
            while child["children"]:
                child = child["children"][0]
            self.assertEqual(child["backgroundColor"], [1.0, 0.0, 0.0, 1.0])
            child["backgroundColor"] = [0.0, 0.0, 1.0, 1.0]
            report["steps"].append({"id": "tap", "tree": tapped})
            recording.write_text(json.dumps(report))
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(runner["replay"](app, None), 0)
            self.assertEqual(output.getvalue(), "launch: PASS\ntap: PASS\n")
            report["steps"][0]["tree"]["class"] = "DifferentWindow"
            recording.write_text(json.dumps(report))
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(runner["replay"](app, 0), 1)
            self.assertIn('tree[0].class: expected "DifferentWindow", got "UIWindow"', output.getvalue())

    def test_standalone_launch_logs_match_oracle(self):
        with tempfile.TemporaryDirectory(prefix="nashi-launch-logs-") as scratch:
            for name in ("LaunchCallApp", "LaunchDelegateApp", "LaunchSceneApp", "LaunchResignApp", "LifeCycleApp"):
                with self.subTest(app=name):
                    result = subprocess.run(
                        [REPOSITORY / "tools/app-launch-log", REPOSITORY / "Tests" / name,
                         REPOSITORY / "Tests" / (name + ".recorded-launch.json"),
                         "--target-log", Path(scratch) / (name + ".log")],
                        capture_output=True, text=True, timeout=400)
                    self.assertEqual(result.returncode, 0, result.stderr)

    def test_scene_phase_log_matches_oracle(self):
        # docs/spec/SwiftUI/EnvironmentActions.md, Q5: the recorded app leaves for Settings by itself.
        with tempfile.TemporaryDirectory(prefix="nashi-scene-phase-") as scratch:
            result = subprocess.run(
                [REPOSITORY / "tools/app-launch-log", REPOSITORY / "Tests/ScenePhaseApp",
                 REPOSITORY / "Tests/ScenePhaseApp.recorded-launch.json",
                 "--target-log", Path(scratch) / "ScenePhaseApp.log"],
                capture_output=True, text=True, timeout=400)
            self.assertEqual(result.returncode, 0, result.stderr)

    def test_swiftui_environment_actions_release_and_draw_colors(self):
        with tempfile.TemporaryDirectory(prefix="nashi-environment-actions-") as scratch:
            executable = Path(scratch) / "environment-actions"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIEnvironmentActions.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout.splitlines(), [
                "none unpresented true", "sheet unpresented true", "sheet dismissed true",
                "cover unpresented true", "cover dismissed true"])
            for case in ("fill", "stroke", "tint"):
                drawn = subprocess.run([executable, case], env=environment, capture_output=True, text=True,
                                       timeout=HANG_LIMIT)
                self.assertEqual(drawn.returncode, 0, f"{case}: {drawn.stderr}")
                self.assertEqual(drawn.stdout.splitlines(), [f"drawn {case}"], case)

    def test_dismiss_probes_match_all_but_their_counts(self):
        # docs/spec/SwiftUI/EnvironmentActions.md, "Records of counts": these probes may fail by the
        # records named here alone, and a failing probe guards nothing.
        def counts_of(prefixes, keys):
            return {prefix + key for prefix in prefixes for key in keys}

        steps = ("mounted", "present", "close", "push", "presentPushed", "closePushed", "pop")
        in_sheet = ("present", "cover", "uncover", "push", "coverPushed", "uncoverPushed", "dismissPushed",
                    "after", "push_again", "pop", "close")
        probes = {
            "dismiss_reader_body_counts":
                counts_of([""], steps) | counts_of(["unbound_", "bare_"], steps[:3]),
            "dismiss_pushed_value_link": {"pushedCounts", "settledCounts"},
            "dismiss_stack_pushed_in_sheet": {step + "Counts" for step in in_sheet},
            "dismiss_stack_root_in_sheet":
                {"afterCounts"} | {prefix + step + "Counts" for prefix in ("unbound_", "bare_")
                                   for step in ("present", "cover", "uncover", "close")},
            "dismiss_controller_presented_by_uikit": {"presentedCounts", "afterCounts"},
        }
        area = "SwiftUI/EnvironmentActions"
        comparator = runpy.run_path(str(REPOSITORY / "tools/comparator/compare.py"))
        documents = self.run_target_probes(area, probes)
        for name, counts in probes.items():
            golden = comparator["loads"]((REPOSITORY / "conformance/goldens" / area / f"{name}.json").read_text())
            actual = comparator["loads"](documents[name])
            for document in (golden, actual):
                kept = [record for record in document["records"] if record["key"] not in counts]
                self.assertEqual(len(document["records"]) - len(kept), len(counts), name)
                self.assertTrue(kept, name)
                document["records"] = kept
            self.assertEqual(comparator["compare_documents"](golden, actual), [], name)
            # The comparison is not blind: each record that is no count, once changed, is reported.
            for index, record in enumerate(actual["records"]):
                changed = dict(actual, records=list(actual["records"]))
                changed["records"][index] = dict(record, value="changed")
                self.assertNotEqual(comparator["compare_documents"](golden, changed), [], (name, record["key"]))

    def test_custom_call_count_probe_matches_all_but_its_counts(self):
        # docs/known-gaps/SwiftUI/Covers.md, "Probes left failing": the probe may fail by the counts of
        # calls of `height(in:)` alone, and a failing probe guards nothing.
        area, name = "SwiftUI/Covers", "custom_call_count"
        counts = {"initialCalls"} | {f"step{step}Calls" for step in range(8)}
        comparator = runpy.run_path(str(REPOSITORY / "tools/comparator/compare.py"))
        golden = comparator["loads"]((REPOSITORY / "conformance/goldens" / area / f"{name}.json").read_text())
        actual = comparator["loads"](self.run_target_probes(area, [name])[name])
        for document in (golden, actual):
            kept = [record for record in document["records"] if record["key"] not in counts]
            self.assertEqual(len(document["records"]) - len(kept), len(counts))
            self.assertTrue(kept)
            document["records"] = kept
        self.assertEqual(comparator["compare_documents"](golden, actual), [])
        # The comparison is not blind: each record that is no count, once changed, is reported.
        for index, record in enumerate(actual["records"]):
            changed = dict(actual, records=list(actual["records"]))
            changed["records"][index] = dict(record, value="changed")
            self.assertNotEqual(comparator["compare_documents"](golden, changed), [], record["key"])

    def run_target_probes(self, area, names):
        """Builds the public probes `names` of `area` with ProbeKit and the probe host for the
        target in a directory of its own, runs them there, and returns their result documents.
        It takes no lock of the worktree: `make check` holds `runner.lock` while the tests run."""
        linux = REPOSITORY / "conformance/ProbeKit/Linux"
        spec = importlib.util.spec_from_file_location("nashi_probe_target", linux / "target.py")
        target = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(target)
        runner = target.runner
        module, area_name = area.split("/")
        with tempfile.TemporaryDirectory(prefix="nashi-probes-") as scratch:
            out = Path(scratch)
            own = {name: runner.Probe(f"{area}/{name}", False, f"probe_{module}_{area_name}_{name}",
                                      (REPOSITORY / "conformance/probes" / area / f"{name}.swift").read_bytes())
                   for name in names}
            flags = target.read_flags(str(REPOSITORY / ".build/nashi-target/flags.json"))
            flags["swiftc_flags"] += ["-D", "NASHI_TARGET_PROBE_HOST"]
            (out / "bin").mkdir()
            with (out / "build.log").open("w") as log:
                target.OUTPUT = log
                try:
                    kit = target.library(flags, "ProbeKit", target.set_sources(str(linux.parent)), str(out), HANG_LIMIT)
                    sources, token = target.stage(str(linux.parent), str(out), own, HANG_LIMIT)
                    staged = target.library(kit, "ProbeStage", sources, str(out / "stage"), HANG_LIMIT)
                    host = out / "bin/ProbeHost"
                    target.command([staged["swiftc"], "-target", staged["triple"], "-swift-version", target.SWIFT_VERSION,
                                    "-module-name", "ProbeHost", "-Onone", *staged["swiftc_flags"],
                                    str(linux / "Host/main.swift"), "-o", str(host), *staged["link_flags"]],
                                   HANG_LIMIT, "the build of the probe host")
                except target.Failed as error:
                    log.flush()
                    self.fail(f"{error}\n{(out / 'build.log').read_text()[-20000:]}")
            repository = runner.Runner(str(REPOSITORY), limiter=[])
            own_runner = runner.Runner(str(out), limiter=[], host=str(host))
            # The fonts and the environment of the repository's runs, in this directory.
            own_runner.host_environment = repository.host_environment
            own_runner.launch([own[name] for name in sorted(own)], token, runner.DEFAULT_TIMEOUT,
                              repository.pin(), repository.public_classes(), ("launch",))
            for name, probe in own.items():
                self.assertEqual(probe.status, "ok", f"{name}: {probe.detail}")
            return {name: probe.document.decode() for name, probe in own.items()}

    def test_touch_delivery_matches_recording(self):
        from contextlib import redirect_stdout
        import io

        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory(prefix="nashi-touch-delivery-") as scratch:
            app = Path(scratch) / "TouchDeliveryApp"
            shutil.copytree(REPOSITORY / "Tests/TouchDeliveryApp", app, ignore=shutil.ignore_patterns(".build"))
            steps = [step["id"] for step in json.loads((app / "scenario.json").read_text())["steps"]]
            with redirect_stdout(io.StringIO()) as output:
                status = runner["replay"](app, None)
            self.assertEqual(status, 0, output.getvalue())
            self.assertEqual(output.getvalue(), "".join(f"{step}: PASS\n" for step in steps))

    def replay_permission_app(self, answer):
        """Replays `Tests/XcodeGenRecordingApp`, its permission step answered with `answer`."""
        from contextlib import redirect_stdout
        import io

        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory(prefix="nashi-permission-replay-") as scratch:
            app = Path(scratch) / "XcodeGenRecordingApp"
            shutil.copytree(REPOSITORY / "Tests/XcodeGenRecordingApp", app,
                            ignore=shutil.ignore_patterns(".build"))
            scenario, recorded = app / "scenario.json", app / "recorded-trees.json"
            if answer == "deny":
                # Only the grant was observed on the oracle. What a refusal shows and logs is
                # this test's reading of the app's own source (src/Sources/main.swift).
                manifest = json.loads(scenario.read_text())
                step = manifest["steps"][1]
                self.assertEqual((step["action"], step["answer"]), ("permission", "grant"))
                step["answer"] = "deny"
                step["wait"]["label"] = "Notifications refused"
                scenario.write_text(json.dumps(manifest))
                text = recorded.read_text()
                for granted, refused in (("Notifications allowed", "Notifications refused"),
                                         ("TurnDemo: granted true", "TurnDemo: granted false")):
                    self.assertIn(granted, text)
                    text = text.replace(granted, refused)
                report = json.loads(text)
                report["scenario_sha256"] = hashlib.sha256(scenario.read_bytes()).hexdigest()
                recorded.write_text(json.dumps(report))
            with redirect_stdout(io.StringIO()) as output:
                status = runner["replay"](app, None)
            self.assertEqual(status, 0, output.getvalue())
            self.assertEqual(output.getvalue(),
                             "launch: PASS\nallow: PASS\nturn: PASS\nturn-back: PASS\n")

    def test_permission_and_rotation_replay_matches_recording(self):
        self.replay_permission_app("grant")

    def test_permission_replay_tells_the_app_of_a_refusal(self):
        self.replay_permission_app("deny")

    def test_tap_reaches_every_window_after_the_key_window_changes(self):
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory(prefix="nashi-tap-windows-") as scratch:
            app = Path(scratch) / "TouchDeliveryApp"
            shutil.copytree(REPOSITORY / "Tests/TouchDeliveryApp", app, ignore=shutil.ignore_patterns(".build"))
            environment = runner["run_environment"]({"timezone": "UTC"})

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=app, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            session = json.loads(command("run", app / "src", "--json"))["session"]
            directory = app / ".nashi/sessions" / session
            pid = int((directory / "pid").read_text())

            def tap(selector, *options):
                before = len((directory / "output.log").read_text().splitlines())
                command("tap", selector, *options)
                return (directory / "output.log").read_text().splitlines()[before:]

            try:
                command("tree")
                # window2 is 160 by 44 at (20,742); the tap makes it the key window.
                self.assertIn("NASHI_TOUCH: window2 becomeKey", tap("60,764"))
                # Its tree is the key window's: the second LogView is its view, at (0,0) in it.
                self.assertIn("NASHI_TOUCH: window2 hitTest (40,22) -> window2.view",
                              tap("type=LogView", "--nth", "2"))
                lines = tap("100,88")
                self.assertIn("NASHI_TOUCH: window hitTest (100,88) -> c0", lines)
                self.assertIn("NASHI_TOUCH: window becomeKey", lines)
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_accessibility_recording_app_launches(self):
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-app-") as scratch:
            app = Path(scratch) / "AccessibilitySessionApp"
            shutil.copytree(REPOSITORY / "Tests/AccessibilitySessionApp", app)
            scenario = json.loads((app / "scenario.json").read_text())

            environment = runner["run_environment"]({"timezone": "UTC"})

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=app, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            built = command("build", app / "src")
            executable = next(line.removeprefix("executable: ") for line in built.splitlines()
                              if line.startswith("executable: "))
            prefix = scenario["logPrefix"]
            recorded = json.loads((REPOSITORY / "Tests/AccessibilitySessionApp/recorded-trees.json").read_text())
            launched = json.loads((REPOSITORY / "Tests/AccessibilitySessionApp/recorded-launch.json").read_text())

            def properties(line):
                record = json.loads(line.removeprefix(prefix))
                del record["window"]
                return {name: [{key: sample[key] for key in ("isElement", "label", "value", "traits")}
                               for sample in (samples if isinstance(samples, list) else [samples])]
                        for name, samples in record.items()}

            def frames(line):
                record = json.loads(line.removeprefix(prefix))
                del record["window"]
                return {name: [(sample.get("fontSize"), sample["frame"])
                               for sample in (samples if isinstance(samples, list) else [samples])]
                        for name, samples in record.items()}

            def entries(node):
                # A node is named by its class and, for a label, its text and font size.
                text = node.get("text", {})
                key = (node["class"], str(text.get("string")), text.get("pointSize", 0))
                own = [(key, node)] if "accessibility" in node else []
                return own + [entry for child in node["children"] for entry in entries(child)]

            def assert_frame(actual, expected, title_size):
                actual, expected = [float(v) for v in actual], [float(v) for v in expected]
                # Title widths follow the fonts: a large title keeps its leading edge, a centred one its centre.
                if title_size is None:
                    for component, value in zip(actual, expected):
                        self.assertAlmostEqual(component, value, delta=1e-5)
                    return
                self.assertAlmostEqual(actual[1], expected[1], delta=1e-5)
                self.assertAlmostEqual(actual[3], expected[3], delta=1e-5)
                if title_size == 34:
                    self.assertAlmostEqual(actual[0], expected[0], delta=1e-5)
                else:
                    self.assertAlmostEqual(actual[0] + actual[2] / 2, expected[0] + expected[2] / 2, delta=1 / 3)

            # Without a session the app reads the inactive values of a launch the runner does not drive.
            direct = {key: value for key, value in environment.items() if key != "NASHI_SESSION_DIRECTORY"}
            with tempfile.TemporaryFile("w+") as printed:
                running = subprocess.Popen([executable], cwd=app, env=direct, stdout=printed, stderr=subprocess.DEVNULL)
                try:
                    # The app goes on running: for 10 seconds at least, and until it has printed what is read.
                    time.sleep(10)

                    def inactive():
                        printed.seek(0)
                        # The last piece is empty or a line still being written.
                        lines = [line for line in printed.read().split("\n")[:-1] if line.startswith(prefix)]
                        self.assertTrue(lines)
                        self.assertEqual(properties(lines[-1]), properties(launched["lines"][-1]))
                        self.assertEqual({name: [frame for _, frame in samples]
                                          for name, samples in frames(lines[-1]).items()},
                                         {name: [frame for _, frame in samples]
                                          for name, samples in frames(launched["lines"][-1]).items()})

                    eventually(inactive)
                    self.assertIsNone(running.poll())
                finally:
                    running.kill()
                    running.wait()

            session = json.loads(command("run", app / "src", "--fixtures", app / "fixtures", "--json"))["session"]
            directory = app / ".nashi/sessions" / session
            pid = int((directory / "pid").read_text())
            try:
                try:
                    tree, ready = runner["capture"](command, scenario["steps"][0]["wait"], None)
                except AssertionError as error:
                    self.fail(f"{error}\n{(directory / 'output.log').read_text()}")
                self.assertTrue(ready)
                self.assertEqual(tree["class"], "UIWindow")
                actual = sorted(entries(tree), key=lambda entry: entry[0])
                expected = sorted(entries(recorded["steps"][0]["tree"]), key=lambda entry: entry[0])
                self.assertEqual([key for key, _ in actual], [key for key, _ in expected])
                self.assertEqual(len({key for key, _ in actual}), len(actual))
                for (key, node), (_, oracle) in zip(actual, expected):
                    with self.subTest(node=key):
                        entry, wanted = node["accessibility"], oracle["accessibility"]
                        for name in ("label", "value", "traits"):
                            self.assertEqual(entry[name], wanted[name])
                        self.assertEqual(entry["frame"], node["rootFrame"])
                        title = key[0] == "UILabel" and key[1] != "Ordinary label"
                        assert_frame(entry["frame"], wanted["frame"], key[2] if title else None)
                lines = [line for line in (directory / "output.log").read_text().splitlines()
                         if line.startswith(prefix)]
                self.assertEqual(properties(lines[-1]), properties(recorded["steps"][0]["logs"][-1]))
                read, wanted = frames(lines[-1]), frames(recorded["steps"][0]["logs"][-1])
                self.assertEqual(read.keys(), wanted.keys())
                for name in read:
                    for (size, frame), (wanted_size, wanted_frame) in zip(read[name], wanted[name], strict=True):
                        with self.subTest(sample=name, size=size):
                            self.assertEqual(size, wanted_size)
                            assert_frame(frame, wanted_frame, size)
                records = [json.loads(line[len(prefix):]) for line in
                           (directory / "output.log").read_text().splitlines() if line.startswith(prefix)]
                self.assertTrue(records)
                record = records[-1]
                for sample in ("ordinaryLabel", "emptyLabel", "plainView", "switch", "slider", "image"):
                    self.assertEqual(set(record[sample]), {"isElement", "label", "value", "traits",
                                                          "frame", "rootFrame", "hidden"})
                for title in ("UIKit inline", "UIKit large", "SwiftUI large"):
                    self.assertIsInstance(record[title], list)
                    self.assertTrue(record[title], title)
                    for label in record[title]:
                        self.assertEqual(set(label), {"isElement", "label", "value", "traits",
                                                      "frame", "rootFrame", "hidden", "fontSize"})
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_minimal_oracle_scenario_fixture_launches_live_tree(self):
        import sys
        from unittest.mock import patch
        with patch.object(sys, "path", [str(REPOSITORY / "harness/tests"), *sys.path]):
            fixture = runpy.run_path(str(REPOSITORY / "harness/tests/minimal_scenario.py"))
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory(prefix="nashi-minimal-scenario-") as scratch:
            app = Path(scratch)
            scenario = fixture["create"](app, launch_only=True)
            project = app / "src" / scenario["project"] / "project.pbxproj"
            document = plistlib.loads(project.read_bytes())
            self.assertEqual(document["archiveVersion"], "1")
            self.assertEqual(document["objectVersion"], "56")

            def command(*args, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=app,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result

            command("build", app / "src")
            session = json.loads(command("run", app / "src", "--fixtures", app / "fixtures", "--json").stdout)["session"]
            pid = int((app / ".nashi/sessions" / session / "pid").read_text())
            try:
                tree, ready = runner["capture"](lambda *args: command(*args).stdout,
                                                 scenario["steps"][0]["wait"], None)
                self.assertTrue(ready)
                self.assertEqual(tree["class"], "UIWindow")
                result = command("type", "--", "café", status=1)
                self.assertIn("session has no text input provider", result.stderr)
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_app_scenario_text_reaches_live_host_provider(self):
        from contextlib import redirect_stdout
        import copy
        import io
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        helpers = runpy.run_path(str(REPOSITORY / "harness/tests/test_oracle_app_tree.py"))
        node = helpers["snapshot_node"]("UILabel", [])
        node["text"] = {"string": "", "pointSize": 12}
        # This explicit host app produces its snapshot from its current input state.
        # The expected trees below test the host protocol, not an Apple observation.
        source = f'''import Foundation
import NashiHost
var focused = false
var text = ""
let template = #"{json.dumps(node)}"#
let server = try SessionRequestServer(tree: {{
    var tree = try! JSONSerialization.jsonObject(with: Data(template.utf8)) as! [String: Any]
    tree["text"] = ["string": text, "pointSize": 12] as [String: Any]
    return String(decoding: try! JSONSerialization.data(withJSONObject: tree), as: UTF8.self)
}}, tap: {{ x, y in
    guard x >= 0, x < 100, y >= 0, y < 40 else {{ return false }}
    focused = true
    text = "focused"
    return true
}}, type: {{ input in
    guard focused else {{ return false }}
    text = input
    return true
}})!
while true {{ try server.serveNextRequest(timeoutMilliseconds: -1) }}
'''
        with tempfile.TemporaryDirectory(prefix="nashi-scenario-input-") as scratch:
            app = Path(scratch)
            package = self.make_package(scratch)
            package.rename(app / "src")
            (app / "src/Sources/MinimalApp/main.swift").write_text(source)
            (app / "fixtures").mkdir()
            (app / "fixtures/body.json").write_text("{}")
            text = "こんにちは"
            manifest = {"version": 1, "project": "MinimalApp.xcodeproj", "target": "MinimalApp",
                        "fixtures": [{"method": "GET", "url": "https://example.invalid/",
                                      "file": "fixtures/body.json", "contentType": "application/json"}],
                        "steps": [{"id": "launch", "action": "launch", "wait": {"type": "any"}},
                                  {"id": "tap", "action": "tap", "element": {"type": "any"}, "wait": {"type": "any"}},
                                  {"id": "type", "action": "type", "element": {"type": "any"},
                                   "text": text, "wait": {"type": "any"}}]}
            data = json.dumps(manifest).encode()
            (app / "scenario.json").write_bytes(data)
            expected = []
            for step, value in zip(manifest["steps"], ("", "focused", text)):
                tree = copy.deepcopy(node)
                tree["text"]["string"] = value
                expected.append({"id": step["id"], "tree": tree})
            expected[0]["waitHeldAtFirstReading"] = True
            report = {"result": 1, "schema": 1, "exit": 0, "ok": True,
                      "scenario_sha256": hashlib.sha256(data).hexdigest(),
                      "oracle_env_sha256": hashlib.sha256((REPOSITORY / "oracle/ORACLE_ENV.json").read_bytes()).hexdigest(),
                      "unmatched_requests": [], "steps": expected}
            (app / "recorded-trees.json").write_text(json.dumps(report))
            with redirect_stdout(io.StringIO()) as output:
                self.assertEqual(runner["replay"](app, None), 0)
            self.assertEqual(output.getvalue(), "launch: PASS\ntap: PASS\ntype: PASS\n")

    def test_app_scenario_replays_and_reports_each_step(self):
        from contextlib import redirect_stdout
        import copy
        import io
        from unittest.mock import patch
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        fixture = HERE / "fixtures/001797679586372-f1a257b6.json"
        initial = runner["compare"].loads(fixture.read_text())["tree"]
        changed = copy.deepcopy(initial)
        changed["class"] = "UIView"
        recorded = copy.deepcopy(initial)
        recorded["class"] = "DifferentWindow"
        # The stand-in command records delivery and returns a stable tree per step.
        steps = [{"id": "launch", "action": "launch", "wait": {"type": "any"}},
                 {"id": "tap", "action": "tap", "element": {"type": "any"},
                  "wait": {"type": "any"}},
                 {"id": "type", "action": "type", "element": {"type": "any"}, "text": "hello",
                  "wait": {"snapshot": {"fixtures": [], "changed": True}}}]
        calls = []
        initial_json = json.loads(fixture.read_text())["tree"]
        changed_json = copy.deepcopy(initial_json)
        changed_json["class"] = "UIView"
        responses = [json.dumps(initial_json)] * 10 + [json.dumps(changed_json)] * 4

        def command(*args):
            calls.append(args)
            if args[0] == "tree":
                return responses.pop(0)
            return ""

        with patch.object(runner["time"], "sleep"), redirect_stdout(io.StringIO()) as output:
            self.assertEqual(runner["replay_steps"](command, steps, [
                {"tree": recorded, "waitHeldAtFirstReading": True}, {"tree": initial}, {"tree": changed}]), 1)
        x, y, w, h = runner["rect"](initial)
        tap = ("tap", f"{x + w / 2},{y + h / 2}")
        reading = ("tree", "--no-client")
        # The first reading that holds, the one the client comes with, and four after it.
        self.assertEqual(calls, [reading, ("tree", "--bring-client")] + [reading] * 4 + [tap] + [reading] * 4 +
                         [tap, ("type", "--", "hello")] + [reading] * 4)
        self.assertEqual(responses, [])
        self.assertEqual(output.getvalue().splitlines(), [
            'launch: FAIL: tree[0].class: expected "DifferentWindow", got "UIWindow"',
            'tap: PASS', 'type: PASS'])

    def test_app_scenario_names_first_unavailable_input_step(self):
        from unittest.mock import patch
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        fixture = HERE / "fixtures/001797679586372-f1a257b6.json"
        raw = json.dumps(json.loads(fixture.read_text())["tree"])
        tree = runner["compare"].loads(raw)
        steps = [{"id": "launch", "action": "launch", "wait": {"type": "any"}},
                 {"id": "search", "action": "type", "element": {"type": "any"},
                  "text": "hello", "wait": {"type": "any"}}]
        for unsupported in ("tap", "type"):
            calls = []
            def command(*args):
                calls.append(args[0])
                if args[0] == unsupported:
                    raise ValueError(f"nashi {unsupported} failed (exit 2)")
                return raw if args[0] == "tree" else ""

            with patch.object(runner["time"], "sleep"):
                with self.assertRaisesRegex(ValueError, f"search: nashi {unsupported} failed"):
                    runner["replay_steps"](command, steps, [{"tree": tree, "waitHeldAtFirstReading": True}] * 2)
            expected = ["tree"] * 6 + ["tap"]
            if unsupported == "type":
                expected.append("type")
            self.assertEqual(calls, expected)

    def test_built_app_sessions(self):
        with tempfile.TemporaryDirectory(prefix="nashi-sessions-") as scratch:
            package = self.make_package(scratch)
            second = self.make_package(package)
            source = package / "Sources/MinimalApp/main.swift"
            source.write_text('''import UIKit
import Glibc
print("Headless session")
fflush(nil)
if CommandLine.arguments.contains("wait") {
    // Longer than the test can take: it ends this session itself.
    sleep(3600)
}
''')
            launcher = REPOSITORY / "nashi"

            def command(*arguments):
                result = subprocess.run([launcher, *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True,
                                        timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            command("build", second, "--configuration", "release")
            first_session = command("run", "--arg", "wait")["session"]
            sessions = package / ".nashi/sessions"
            first_directory = sessions / first_session
            pid = int((first_directory / "pid").read_text())
            try:
                os.kill(pid, 0)
                log = first_directory / "output.log"
                deadline = time.monotonic() + HANG_LIMIT
                while log.read_text() != "Headless session\n" and time.monotonic() < deadline:
                    time.sleep(0.01)
                self.assertEqual(log.read_text(), "Headless session\n")
                first_data = command("fs", "path")["path"]
                self.assertTrue(Path(first_data).is_dir())
                second_session = command("run", second, "--wait")["session"]
                self.assertNotEqual(first_session, second_session)
                self.assertEqual((sessions / second_session / "output.log").read_text(), "MinimalApp\n")
                second_data = command("fs", "path", "--session", second_session)["path"]
                self.assertNotEqual(first_data, second_data)
                self.assertEqual(command("fs", "path")["path"], second_data)
                self.assertEqual(command("fs", "path", "--session", first_session)["path"], first_data)
                self.assertEqual((sessions / "latest").readlink(), Path(second_session))
                self.assertFalse((second / ".nashi").exists())
            finally:
                os.kill(pid, signal.SIGTERM)

    def test_run_builds_missing_app_and_keeps_installed_app_launch(self):
        with tempfile.TemporaryDirectory(prefix="nashi-sessions-") as scratch:
            package = self.make_package(scratch)
            launcher = REPOSITORY / "nashi"

            def command(*arguments):
                result = subprocess.run([launcher, *arguments, "--json"], cwd=scratch,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            products = package / ".build/nashi/debug"
            products.mkdir(parents=True)
            (products / "MinimalApp.APP").mkdir()
            (products / ".hidden").touch()
            session = command("run", package, "--wait")["session"]
            sessions = Path(scratch) / ".nashi/sessions"
            self.assertEqual((sessions / session / "output.log").read_text(), "MinimalApp\n")
            executable = package / ".build/nashi/debug/MinimalApp.app/MinimalApp"

            local_executable = Path(scratch) / "demo"
            shutil.copy2(executable, local_executable)
            local_directory = Path(scratch) / "directory.app"
            local_directory.mkdir()
            for name, installed_executable in ((local_executable.name, local_executable),
                                               (local_directory.name, executable)):
                with self.subTest(name=name):
                    data = command("install", name, installed_executable)["path"]
                    local_session = command("run", name, "--wait")["session"]
                    self.assertEqual((sessions / local_session / "output.log").read_text(), "MinimalApp\n")
                    self.assertEqual(command("fs", "path", "--session", local_session)["path"], data)

            project_alias = Path(scratch) / "project"
            project_alias.symlink_to(package)
            project_installed_data = command("install", project_alias.name, executable)["path"]
            project_session = command("run", project_alias.name, "--wait")["session"]
            project_data = command("fs", "path", "--session", project_session)["path"]
            self.assertEqual(project_data, command("fs", "path", "--session", session)["path"])
            self.assertNotEqual(project_data, project_installed_data)

            installed = command("install", "legacy.app", executable)["path"]
            legacy_session = command("run", "legacy.app", "--wait")["session"]
            self.assertEqual((sessions / legacy_session / "output.log").read_text(), "MinimalApp\n")
            self.assertEqual(command("fs", "path")["path"], installed)
            self.assertNotEqual(command("fs", "path", "--session", session)["path"], installed)
            missing = subprocess.run([launcher, "fs", "path", "--session", "0" * 32, "--json"],
                                     cwd=scratch, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(missing.returncode, 5, missing.stderr)
            self.assertEqual(missing.stdout, "")
            self.assertEqual(json.loads(missing.stderr)["error"]["code"], 5)

            bad_executable = Path(scratch) / "bad-executable"
            bad_executable.write_text("invalid executable format\n")
            bad_executable.chmod(0o700)
            command("install", "broken.app", bad_executable)
            before = set(sessions.iterdir())
            failed = subprocess.run([launcher, "run", "broken.app", "--json"], cwd=scratch,
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(failed.returncode, 1, failed.stderr)
            self.assertEqual(failed.stdout, "")
            self.assertEqual(set(sessions.iterdir()), before)
            self.assertEqual((sessions / "latest").readlink(), Path(legacy_session))

    def test_run_rejects_malformed_build_products(self):
        with tempfile.TemporaryDirectory(prefix="nashi-sessions-") as scratch:
            package = self.make_package(scratch)
            products = package / ".build/nashi/debug"
            products.parent.mkdir(parents=True)
            bundle = products / "MinimalApp.app"
            command = [REPOSITORY / "nashi", "run", package]

            def rejected(path, message):
                result = subprocess.run(command, cwd=scratch, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertEqual(result.stderr, f"nashi: {path} {message}\n")

            for path in (products, bundle):
                for kind in ("file", "symlink", "fifo"):
                    with self.subTest(path=path.name, kind=kind):
                        if kind == "file":
                            path.touch()
                        elif kind == "symlink":
                            path.symlink_to(package)
                        else:
                            os.mkfifo(path)
                        rejected(path, "must be a directory")
                        path.unlink()
                path.mkdir()
            executable = bundle / "MinimalApp"
            for kind in ("directory", "symlink", "fifo"):
                with self.subTest(kind=kind):
                    if kind == "directory":
                        executable.mkdir()
                    elif kind == "symlink":
                        executable.symlink_to(package / "Package.swift")
                    else:
                        os.mkfifo(executable)
                    rejected(executable, "must be a regular file")
                    if kind == "directory":
                        executable.rmdir()
                    else:
                        executable.unlink()

    def test_run_uses_latest_successful_build_across_configurations_and_names(self):
        with tempfile.TemporaryDirectory(prefix="nashi-published-") as scratch:
            package = self.make_package(scratch)
            launcher = REPOSITORY / "nashi"

            def command(*arguments, status=0):
                result = subprocess.run([launcher, *arguments, "--json"], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                if status == 0:
                    return json.loads(result.stdout)
                self.assertEqual(result.stdout, "")

            def verify_run(expected):
                session = command("run", "--wait")["session"]
                log = package / ".nashi/sessions" / session / "output.log"
                self.assertEqual(log.read_text(), expected + "\n")

            source = package / "Sources/MinimalApp/main.swift"
            debug = command("build")
            verify_run("MinimalApp")
            latest = package / ".build/nashi/latest"
            latest.unlink()
            verify_run("MinimalApp")  # A build from before publication records existed.
            source.write_text('import UIKit\nprint("Release update")\n')
            release = command("build", "--configuration", "release")
            self.assertTrue(Path(debug["executable"]).is_file())
            newer = Path(release["bundle"]).stat().st_mtime_ns + 1_000_000_000
            os.utime(debug["bundle"], ns=(newer, newer))
            verify_run("Release update")

            published = latest.readlink()
            earlier = Path(release["executable"]).read_bytes()
            source.write_text('import UIKit\n#error("failed update")\n')
            command("build", status=3)
            sessions = set((package / ".nashi/sessions").iterdir())
            command("run", status=3)
            self.assertEqual(set((package / ".nashi/sessions").iterdir()), sessions)
            self.assertEqual(latest.readlink(), published)
            self.assertEqual(Path(release["executable"]).read_bytes(), earlier)
            source.write_text('import UIKit\nprint("Release update")\n')
            verify_run("Release update")

            source.parent.rename(source.parent.with_name("RenamedApp"))
            source = package / "Sources/RenamedApp/main.swift"
            source.write_text('import UIKit\nprint("Renamed executable")\n')
            manifest = package / "Package.swift"
            manifest.write_text(MANIFEST.replace('executableTarget(name: "MinimalApp")',
                                                 'executableTarget(name: "RenamedApp")'))
            plist = package / "Info.plist"
            plist.write_text(plist.read_text().replace("MinimalApp", "RenamedApp"))
            renamed = command("build")
            self.assertTrue(Path(debug["executable"]).is_file())
            self.assertTrue(Path(release["executable"]).is_file())
            self.assertTrue(Path(renamed["executable"]).is_file())
            verify_run("Renamed executable")

            target = latest.readlink()
            latest.unlink()
            for kind in ("file", "directory", "fifo", "absolute", "outside", "missing"):
                with self.subTest(kind=kind):
                    if kind == "file":
                        latest.touch()
                    elif kind == "directory":
                        latest.mkdir()
                    elif kind == "fifo":
                        os.mkfifo(latest)
                    elif kind == "absolute":
                        latest.symlink_to(renamed["executable"])
                    elif kind == "outside":
                        latest.symlink_to("../debug/RenamedApp.app/RenamedApp")
                    else:
                        latest.symlink_to("debug/Missing.app/Missing")
                    command("run", status=1)
                    if kind == "directory":
                        source.write_text('import UIKit\nprint("Unpublished update")\n')
                        command("build", status=1)
                        latest.rmdir()
                    else:
                        latest.unlink()
            latest.symlink_to(target)
            # The build that could not be published left the earlier bundle in place.
            self.assertEqual(subprocess.check_output([renamed["executable"]], text=True, timeout=HANG_LIMIT),
                             "Renamed executable\n")
            source.write_text('import UIKit\nprint("Renamed executable")\n')
            verify_run("Renamed executable")

    def test_build_and_compiler_diagnostics(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch)
            command = [REPOSITORY / "nashi", "build", package, "--json"]
            built = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(built.returncode, 0, built.stderr)
            paths = json.loads(built.stdout)
            executable = Path(paths["executable"])
            bundle = Path(paths["bundle"])
            self.assertEqual(executable, bundle / "MinimalApp")
            self.assertEqual((bundle / "Info.plist").read_bytes(),
                             (package / "Info.plist").read_bytes())
            linked = subprocess.run(["ldd", executable], capture_output=True, text=True)
            self.assertEqual(linked.returncode, 0, linked.stderr)
            libraries = dict(line.strip().split(" => ", 1) for line in linked.stdout.splitlines()
                             if " => " in line)
            self.assertIn("libUIKit.so", libraries)
            self.assertEqual(Path(libraries["libUIKit.so"].split(" (", 1)[0]).resolve(),
                             (REPOSITORY / ".build/nashi-target/UIKit/lib/libUIKit.so").resolve())
            run = subprocess.run([executable], capture_output=True, text=True)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout, "MinimalApp\n")

            source = package / "Sources/MinimalApp/main.swift"
            source.write_text("import UIKit\nlet count: Int = \"wrong\"\n")
            failed = subprocess.run(command, capture_output=True, text=True)
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            direct = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-module-name", "MinimalApp",
                 "-swift-version", "6", "-Onone", "-DSWIFT_PACKAGE", "-DDEBUG",
                 "-package-name", "minimal_app", *flags["swiftc_flags"], str(source), *flags["link_flags"],
                 "-o", str(Path(scratch) / "direct")],
                cwd=package, capture_output=True, text=True)
            self.assertNotEqual(direct.returncode, 0)
            self.assertEqual(failed.returncode, 3)
            self.assertEqual(failed.stderr, direct.stderr)
            self.assertEqual(failed.stdout, "")
            run = subprocess.run([executable], capture_output=True, text=True)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout, "MinimalApp\n")

    def test_manifest_compiler_failure_has_build_status(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch, MANIFEST + '\n#error("broken manifest")\n')
            failed = subprocess.run([REPOSITORY / "nashi", "build", package],
                                    capture_output=True, text=True)
            self.assertEqual(failed.returncode, 3, failed.stderr)
            self.assertEqual(failed.stdout, "")
            self.assertRegex(failed.stderr, r"Package\.swift:\d+:\d+: error: broken manifest")

    def test_swiftpm_compilation_conditions_and_package_access(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch)
            source = package / "Sources/MinimalApp/main.swift"
            source.write_text('''import UIKit
package func configuration() -> String {
    #if DEBUG
    return "debug"
    #else
    return "release"
    #endif
}
#if SWIFT_PACKAGE
print("SwiftPM " + configuration())
#else
print("missing SWIFT_PACKAGE")
#endif
''')
            for configuration in ("debug", "release"):
                with self.subTest(configuration=configuration):
                    built = subprocess.run([REPOSITORY / "nashi", "build", package,
                                            "--configuration", configuration, "--json"],
                                           capture_output=True, text=True)
                    self.assertEqual(built.returncode, 0, built.stderr)
                    executable = json.loads(built.stdout)["executable"]
                    run = subprocess.run([executable], capture_output=True, text=True)
                    self.assertEqual(run.returncode, 0, run.stderr)
                    self.assertEqual(run.stdout, f"SwiftPM {configuration}\n")

            (package / "Package.swift").write_text(
                MANIFEST.replace('name: "MinimalApp")]', 'name: "MinimalApp", packageAccess: false)]'))
            failed = subprocess.run([REPOSITORY / "nashi", "build", package],
                                    capture_output=True, text=True)
            self.assertEqual(failed.returncode, 3, failed.stderr)
            self.assertEqual(failed.stdout, "")
            self.assertRegex(failed.stderr, r"main\.swift:\d+:\d+: error: .*package name")

    def test_manifest_swift_language_mode(self):
        cases = (
            (MANIFEST, "6"),
            (MANIFEST.replace("swift-tools-version: 6.0", "swift-tools-version: 5.9")
             .replace(".v18", ".v17"), "5"),
            (MANIFEST.replace('targets: [.executableTarget(name: "MinimalApp")]',
                              'targets: [.executableTarget(name: "MinimalApp")], swiftLanguageModes: [.v5]'), "5"),
            (MANIFEST.replace('targets: [.executableTarget(name: "MinimalApp")]',
                              'targets: [.executableTarget(name: "MinimalApp")], swiftLanguageModes: [.v6, .v5]'), "6"),
        )
        for manifest, expected in cases:
            with self.subTest(manifest=manifest), tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
                package = self.make_package(scratch, manifest)
                source = package / "Sources/MinimalApp/main.swift"
                source.write_text('''import UIKit
#if swift(>=6.0)
print("6")
#else
print("5")
#endif
''')
                built = subprocess.run([REPOSITORY / "nashi", "build", package, "--json"],
                                       capture_output=True, text=True)
                self.assertEqual(built.returncode, 0, built.stderr)
                executable = json.loads(built.stdout)["executable"]
                run = subprocess.run([executable], capture_output=True, text=True)
                self.assertEqual(run.returncode, 0, run.stderr)
                self.assertEqual(run.stdout, expected + "\n")

    def test_build_compiles_asset_and_string_catalogs(self):
        manifest = MANIFEST.replace('name: "MinimalApp")]',
            'name: "MinimalApp", resources: [.process("Assets.xcassets"), .process("Localizable.xcstrings")])]')
        with tempfile.TemporaryDirectory(prefix="nashi-resources-") as scratch:
            package = self.make_package(scratch, manifest)
            target = package / "Sources/MinimalApp"
            assets = target / "Assets.xcassets"
            metadata = {"info": {"author": "xcode", "version": 1}}

            def write_json(path, document):
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(json.dumps(document))

            write_json(assets / "Contents.json", metadata)
            write_json(assets / "Accent.colorset/Contents.json", {**metadata, "colors": [
                {"idiom": "universal", "color": {"color-space": "srgb", "components":
                    {"red": "0.25", "green": "0x80", "blue": "0.75", "alpha": "1.000"}}}]})
            icon = assets / "AppIcon.appiconset"
            write_json(icon / "Contents.json", {**metadata, "images": [
                {"idiom": "universal", "size": "1024x1024", "filename": "AppIcon.png"}]})
            image = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+X2uoAAAAASUVORK5CYII=")
            (icon / "AppIcon.png").write_bytes(image)
            catalog = target / "Localizable.xcstrings"
            strings = {"version": "1.0", "sourceLanguage": "en", "strings": {
                "Hello": {"localizations": {"de": {"stringUnit": {"state": "translated", "value": "Hallo"}}}},
                "Hello %@": {"localizations": {"de": {"stringUnit": {"state": "translated", "value": "Hallo %@"}}}},
                "User %@": {"localizations": {"de": {"stringUnit": {"state": "translated", "value": "Angemeldete Person %@"}}}}}}
            write_json(catalog, strings)
            (target / "main.swift").write_text('''import UIKit
import SwiftUI
let color = UIColor(named: "Accent")!
precondition(UIColor(named: "") == nil && UIColor(named: "Missing") == nil)
precondition(color.cgColor.colorSpace?.name == CGColorSpace.sRGB)
var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
precondition(color.getRed(&r, green: &g, blue: &b, alpha: &a))
precondition(abs(r - 0.25) < 0.00001 && abs(g - 128.0/255) < 0.00001 && abs(b - 0.75) < 0.00001 && a == 1)
for language in ["en", "de"] {
    let locale = Locale(identifier: language)
    let greeting = String(localized: LocalizedStringResource("Hello", locale: locale))
    let format = String(localized: LocalizedStringResource("Hello %@", locale: locale))
    print(greeting)
    print(String.localizedStringWithFormat(format, "Ada"))
}
let proposed = CGSize(width: 500, height: 500)
let name = "Ada"
let german = UIHostingController(rootView: Text("User \\(name)").environment(\\.locale, Locale(identifier: "de")))
let english = UIHostingController(rootView: Text("User \\(name)").environment(\\.locale, Locale(identifier: "en")))
let translated = UIHostingController(rootView: Text(verbatim: "Angemeldete Person Ada"))
let untranslated = UIHostingController(rootView: Text(verbatim: "User Ada"))
let germanSize = german.sizeThatFits(in: proposed)
let englishSize = english.sizeThatFits(in: proposed)
precondition(germanSize == translated.sizeThatFits(in: proposed))
precondition(englishSize == untranslated.sizeThatFits(in: proposed))
precondition(germanSize.width > englishSize.width)
''')
            command = [REPOSITORY / "nashi", "build", package, "--json"]
            built = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(built.returncode, 0, built.stderr)
            products = json.loads(built.stdout)
            bundle = Path(products["bundle"])
            self.assertEqual((bundle / "NashiAppIcons/AppIcon/AppIcon.png").read_bytes(), image)
            self.assertEqual(plistlib.loads((bundle / "Info.plist").read_bytes())["CFBundleDevelopmentRegion"], "en")
            run = subprocess.run([products["executable"]], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout, "Hello\nHello Ada\nHallo\nHallo Ada\n")

            unsupported = assets / "Photo.imageset"
            write_json(unsupported / "Contents.json", metadata)
            rejected = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(rejected.returncode, 1, rejected.stderr)
            self.assertIn("Photo.imageset: expected images", rejected.stderr)
            shutil.rmtree(unsupported)
            unsupported = assets / "Glyph.symbolset"
            write_json(unsupported / "Contents.json", metadata)
            rejected = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(rejected.returncode, 1, rejected.stderr)
            self.assertIn("unsupported asset kind .symbolset", rejected.stderr)
            shutil.rmtree(unsupported)
            strings["strings"]["Hello"]["localizations"]["de"] = {"variations": {"plural": {}}}
            write_json(catalog, strings)
            rejected = subprocess.run(command, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(rejected.returncode, 1, rejected.stderr)
            self.assertIn("unsupported string catalog kind variations", rejected.stderr)
            self.assertEqual((bundle / "NashiAppIcons/AppIcon/AppIcon.png").read_bytes(), image)

    def test_swiftui_environment_comparison(self):
        with tempfile.TemporaryDirectory(prefix="nashi-environment-comparison-") as scratch:
            executable = Path(scratch) / "environment-comparison"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIEnvironmentComparison.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_first_screen_layout(self):
        with tempfile.TemporaryDirectory(prefix="nashi-first-screen-layout-") as scratch:
            executable = Path(scratch) / "first-screen-layout"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIFirstScreenLayout.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_form_parts_picture_and_taps(self):
        with tempfile.TemporaryDirectory(prefix="nashi-form-parts-") as scratch:
            executable = Path(scratch) / "form-parts"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIFormParts.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "form-parts", executable)
            session = command("run", "form-parts").strip()
            latest = Path(scratch) / ".nashi/sessions" / session
            pid = int((latest / "pid").read_text())

            def events():
                return [line for line in (latest / "output.log").read_text().splitlines() if line.startswith("form ")]

            def picture():
                image = Path(scratch) / "window.png"
                command("screenshot", "-o", image)
                return png_pixels(image.read_bytes())

            # The box in points of the pixels in a region that differ from the ground, and the one that differs most.
            def ink(pixel, left, top, right, bottom, ground):
                found, strongest, most = [], None, 0
                for y in range(top * 3, bottom * 3):
                    for x in range(left * 3, right * 3):
                        color = pixel(x, y)
                        far = sum(abs(a - b) for a, b in zip(color, ground))
                        if far > 40:
                            found.append((x / 3, y / 3))
                            if far > most:
                                strongest, most = color, far
                self.assertTrue(found, (left, top, right, bottom))
                return (min(x for x, _ in found), min(y for _, y in found),
                        max(x for x, _ in found), max(y for _, y in found)), strongest

            def near(color, expected):
                self.assertLess(sum(abs(a - b) for a, b in zip(color, expected)), 30, (color, expected))

            def inside(box, left, top, right, bottom):
                self.assertTrue(left <= box[0] and top <= box[1] and box[2] <= right and box[3] <= bottom,
                                (box, (left, top, right, bottom)))

            ground, white, black = (242, 242, 247), (255, 255, 255), (0, 0, 0)
            gray, blue, green = (138, 138, 142), (0, 136, 255), (52, 199, 89)
            try:
                time.sleep(2)
                pixel = picture()
                # The ground and the two cards: rows of 52 points from 97.
                near(pixel(8 * 3, 500 * 3), ground)
                for y in (101, 297):
                    near(pixel(200 * 3, y * 3), white)
                near(pixel(200 * 3, 320 * 3), ground)
                # A title, its switch; a symbol, its title and switch.
                box, color = ink(pixel, 32, 105, 200, 141, white)
                inside(box, 32, 110, 100, 136)
                near(color, black)
                near(pixel(318 * 3, 123 * 3), green)
                box, color = ink(pixel, 32, 157, 64, 193, white)
                inside(box, 32, 162, 60, 188)
                box, color = ink(pixel, 68, 157, 200, 193, white)
                inside(box, 72, 162, 130, 188)
                near(pixel(318 * 3, 175 * 3), green)
                # A title and its value, a button's title, the header and the last row.
                box, color = ink(pixel, 20, 207, 160, 247, white)
                inside(box, 32, 215, 90, 240)
                near(color, black)
                box, color = ink(pixel, 240, 207, 382, 247, white)
                inside(box, 300, 215, 370, 240)
                near(color, gray)
                box, color = ink(pixel, 20, 259, 160, 299, white)
                inside(box, 32, 266, 90, 293)
                near(color, blue)
                box, color = ink(pixel, 20, 312, 160, 350, ground)
                inside(box, 32, 312, 90, 350)
                box, color = ink(pixel, 20, 360, 160, 395, white)
                inside(box, 32, 362, 80, 395)

                # A separator ends each row but the last, from the row's first text to 32 points
                # from the right; the symbol row's starts past the icon's column.
                for y, left in ((148, 32), (200, 72), (252, 32)):
                    line = pixel(200 * 3, y * 3 + 1)
                    self.assertGreater(sum(abs(a - b) for a, b in zip(line, white)), 10, (y, line))
                    near(pixel((left - 4) * 3, y * 3 + 1), white)
                    self.assertGreater(sum(abs(a - b) for a, b in zip(pixel((left + 2) * 3, y * 3 + 1), white)), 10)

                # The second card: a plain row of 52 points, then two rows with a title over its subtitle.
                card = next(y for y in range(310, 400) if pixel(200 * 3, y * 3 + 1) == white)
                half = (128, 128, 128)
                for top, value_left in ((card + 52, 300), (card + 124, None)):
                    title, color = ink(pixel, 20, top + 4, 240, top + 34, white)
                    near(color, black)
                    subtitle, color = ink(pixel, 20, top + 36, 240, top + 68, white)
                    near(color, half)
                    inside(title, 32, top + 8, 100, top + 34)
                    inside(subtitle, 32, top + 36, 180, top + 64)
                    self.assertLess(title[3], subtitle[1])
                    if value_left:
                        box, color = ink(pixel, 240, top + 8, 382, top + 64, white)
                        inside(box, value_left, top + 22, 370, top + 52)
                        near(color, gray)
                    else:
                        near(pixel(318 * 3, (top + 36) * 3), green)

                command("tap", "340,%d" % (card + 160))
                time.sleep(1)
                self.assertEqual(events(), ["form subtitled false"])
                command("tap", "340,123")
                time.sleep(1)
                command("tap", "340,175")
                time.sleep(1)
                self.assertEqual(events()[1:], ["form sound false", "form trash false"])
                pixel = picture()
                self.assertGreater(sum(abs(a - b) for a, b in zip(pixel(318 * 3, 123 * 3), green)), 60)
                command("tap", "50,279")
                time.sleep(1)
                self.assertEqual(events()[3:], ["form open"])

                # The icon, title, description and action of the unavailable content, centered in that order.
                pixel = picture()
                boxes = []
                for top, bottom, expected in ((360, 440, gray), (440, 471, black), (471, 497, gray), (503, 540, blue)):
                    box, color = ink(pixel, 0, top, 402, bottom, white)
                    near(color, expected)
                    self.assertAlmostEqual((box[0] + box[2]) / 2, 201, delta=2)
                    boxes.append(box)
                for above, below in zip(boxes, boxes[1:]):
                    self.assertLess(above[3], below[1])
                self.assertGreater(boxes[0][3] - boxes[0][1], 40)
                action = boxes[-1]
                command("tap", "%d,%d" % ((action[0] + action[2]) / 2, (action[1] + action[3]) / 2))
                time.sleep(1)
                self.assertEqual(events()[4:], ["form add"])

                # A search's magnifying glass, title and description, centered in that order; the
                # title with a query is wider than without one.
                def searched():
                    pixel = picture()
                    boxes = []
                    for top, bottom, expected in ((360, 446, gray), (446, 474, black), (474, 510, gray)):
                        box, color = ink(pixel, 0, top, 402, bottom, white)
                        near(color, expected)
                        self.assertAlmostEqual((box[0] + box[2]) / 2, 201, delta=3)
                        boxes.append(box)
                    for above, below in zip(boxes, boxes[1:]):
                        self.assertLess(above[3], below[1])
                    icon, words, description = boxes
                    self.assertAlmostEqual(icon[2] - icon[0], icon[3] - icon[1], delta=3)
                    self.assertGreater(icon[3] - icon[1], 40)
                    self.assertGreater(description[2] - description[0], 220)
                    band = [pixel(x, y) for y in range(360 * 3, 510 * 3) for x in range(402 * 3)]
                    return words[2] - words[0], band

                # Each search draws what a view built with its words draws.
                def worded(tap):
                    width, band = searched()
                    command("tap", "201,410")
                    time.sleep(1)
                    self.assertEqual(events()[-1], "form search %d" % tap)
                    self.assertEqual(searched()[1], band)
                    return width

                with_query = worded(1)
                command("tap", "201,410")
                time.sleep(1)
                self.assertEqual(events()[-1], "form search 2")
                without_query = worded(3)
                self.assertGreater(with_query, without_query + 60)
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_tab_view_under_a_tint(self):
        with tempfile.TemporaryDirectory(prefix="nashi-tab-tint-") as scratch:
            executable = Path(scratch) / "tab-tint"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITabTint.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def count(pixel, left, top, right, bottom, expected):
                return sum(all(abs(a - b) <= 8 for a, b in zip(pixel(column, row), expected))
                           for row in range(round(top * 3), round(bottom * 3))
                           for column in range(round(left * 3), round(right * 3)))

            # The bar shows the tint 10 levels darker than the content does.
            outer, inner, in_bar = (204, 51, 128), (26, 153, 51), (194, 41, 118)
            command("install", "tab-tint", executable)
            session = command("run", "tab-tint", "--appearance", "light").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                for selected, name in enumerate(("One", "Two", "Three")):
                    with self.subTest(name):
                        def titles(tree):
                            return {node["text"]["string"]: node["rootFrame"] for node in tree_nodes(tree)
                                    if node.get("text") and node["text"]["string"] in ("One", "Two", "Three")}

                        if selected:
                            command("tap", f"{(115, 201, 287)[selected]},822")
                        settled_screen(command, lambda tree: self.assertEqual(len(titles(tree)), 3))
                        frames = titles(json.loads(command("tree", "--no-client")))
                        image = Path(scratch) / f"{name}.png"
                        command("screenshot", "-o", str(image))
                        pixel = png_pixels(image.read_bytes())
                        for index, title in enumerate(("One", "Two", "Three")):
                            x, y, width, height = frames[title]
                            top = y - 39  # The bar's top.
                            middle = x + width / 2
                            for part in ((x, y, x + width, y + height), (middle - 15, top + 10, middle + 15, top + 37)):
                                found = count(pixel, *part, in_bar)
                                if index == selected:
                                    self.assertGreater(found, 8, (title, part))
                                else:
                                    self.assertEqual(found, 0, (title, part))
                                self.assertEqual(count(pixel, *part, inner), 0, (title, part))
                        # The content above the bar: the rectangle alone has 45000 pixels.
                        own, other = (inner, outer) if name == "Two" else (outer, inner)
                        self.assertGreater(count(pixel, 101, 62, 301, 780, own), 45000)
                        self.assertEqual(count(pixel, 101, 62, 301, 780, other), 0)
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_tab_view_taps_and_accessibility(self):
        with tempfile.TemporaryDirectory(prefix="nashi-tab-view-") as scratch:
            executable = Path(scratch) / "tab-view"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITabView.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def nodes(node):
                yield node
                for child in node["children"]:
                    yield from nodes(child)

            # Each item of the bar as (label, value, traits, frame's x), and the strings of the labels.
            def read():
                found = list(nodes(json.loads(command("tree"))))
                # The item views are the elements of a private class; the rest are labels.
                items = [node["accessibility"] for node in found
                         if node.get("accessibility") and node["class"] == "<private>"]
                texts = [node["text"]["string"] for node in found if node.get("text")]
                return [(item["label"], item["value"], item["traits"], item["frame"][0]) for item in items], texts

            button, selected = 1, 1 | 8
            command("install", "tab-view", executable)
            session = command("run", "tab-view").strip()
            latest = Path(scratch) / ".nashi/sessions" / session
            pid = int((latest / "pid").read_text())

            def events():
                return [line for line in (latest / "output.log").read_text().splitlines() if line.startswith("tab ")]

            try:
                def loaded(tree):
                    strings = [node["text"]["string"] for node in tree_nodes(tree) if node.get("text")]
                    self.assertTrue({"Harbour", "One", "Two", "3"} <= set(strings), strings)
                    self.assertEqual(events(), ["tab appear one"])

                settled_screen(command, loaded)
                command("tree", "--bring-client")

                def first():
                    items, texts = read()
                    self.assertEqual([item[:3] for item in items], [("One", None, selected), ("Two", "3", button)])
                    self.assertLess(items[0][3], items[1][3])
                    self.assertIn("Harbour", texts)

                eventually(first)
                command("tap", "244,822")

                def second():
                    items, texts = read()
                    self.assertEqual([item[:3] for item in items], [("One", None, button), ("Two", "3", selected)])
                    self.assertNotIn("Harbour", texts)
                    self.assertEqual(events(), ["tab appear one", "tab write 2", "tab appear two", "tab disappear one"])

                eventually(second)
                command("tap", "158,822")

                def third():
                    items, texts = read()
                    self.assertIn("Harbour", texts)
                    self.assertEqual(events()[4:], ["tab write 1", "tab appear one", "tab disappear two"])

                eventually(third)
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_tab_bar_look_keyboard_and_traps(self):
        with tempfile.TemporaryDirectory(prefix="nashi-tab-bar-") as scratch:
            executable = Path(scratch) / "tab-bar"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITabBarLook.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def run(case):
                return subprocess.run([executable, case], env=environment, capture_output=True, text=True,
                                      timeout=HANG_LIMIT)

            for case in ("look", "keyboard", "passes", "body-traits"):
                with self.subTest(case):
                    result = run(case)
                    self.assertEqual(result.returncode, 0, result.stderr)
            for case, member in (("tag-in-body", "View.tag(_:includeOptional:)"),
                                 ("badge-in-body", "View.badge(_:)"),
                                 ("item-in-body", "View.tabItem(_:)"),
                                 ("item-below-in-body", "View.tabItem(_:)"),
                                 ("toolbar-badge", "View.badge(_:)")):
                with self.subTest(case):
                    trapped = run(case)
                    self.assertLess(trapped.returncode, 0, trapped.stderr)
                    self.assertIn(f"unimplemented API reached: {member} (declared at", trapped.stderr)

    def test_swiftui_short_last_word_in_a_text_of_two_sizes(self):
        with tempfile.TemporaryDirectory(prefix="nashi-short-end-parts-") as scratch:
            executable = Path(scratch) / "short-end-parts"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIShortEndParts.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            small, large, both = (tuple(map(float, line.split())) for line in run.stdout.splitlines())
            # The large part alone takes two lines.
            self.assertGreater(large[1], 60)
            self.assertLess(large[1], 90)
            # "iiiiiiiiiiiiiiii WW " and its space; the moved second line would be some 235 wide.
            self.assertLess(large[0], 200)
            self.assertEqual(both[0], max(small[0], large[0]))
            self.assertAlmostEqual(both[1], small[1] + large[1], delta=1)

    def test_swiftui_long_japanese_text_layout_is_fast(self):
        with tempfile.TemporaryDirectory(prefix="nashi-long-text-") as scratch:
            executable = Path(scratch) / "long-text"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUILongText.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"),
                               NASHI_SYSTEM_FONT_JAPANESE_REGULAR=str(REPOSITORY / "ThirdParty/biz-udgothic/BIZUDGothic-Regular.ttf"),
                               NASHI_SYSTEM_FONT_JAPANESE_BOLD=str(REPOSITORY / "ThirdParty/biz-udgothic/BIZUDGothic-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            width, height, first, again, unbounded, reasked = (float(value) for value in run.stdout.split())
            # 2000 characters of about 17 points fill between 100 and 150 lines of 300 points.
            self.assertGreater(width, 270)
            self.assertLessEqual(width, 300)
            self.assertGreater(height, 100 * 17)
            self.assertLess(height, 150 * 25)
            print(f"long text: first layout {first:.3f} s, again {again:.4f} s ", file=sys.stderr)
            self.assertLessEqual(first, 0.5)
            self.assertLess(again, first / 4)
            self.assertLess(reasked, unbounded / 4)

    def test_swiftui_text_contents_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-contents-picture-") as scratch:
            executable = Path(scratch) / "text-contents-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITextContentsPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "text-contents-picture", executable)
            session = command("run", "text-contents-picture", "--appearance", "light").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                time.sleep(2)
                image = Path(scratch) / "contents.png"
                command("screenshot", "-o", str(image))
            finally:
                os.kill(pid, signal.SIGKILL)
            pixel = png_pixels(image.read_bytes())

            def black(color):
                return max(color[:3]) < 80

            def red(color):
                return color[0] > 200 and max(color[1], color[2]) < 60

            def green(color):
                return color[1] > 200 and max(color[0], color[2]) < 60

            def blue(color):
                return color[2] > 200 and max(color[0], color[1]) < 60

            def link(color):
                return color[2] > 200 and color[0] < 80 and 80 < color[1] < 180

            def found(slot, matches):
                """The matching pixels of a slot, as (column, row) from its top left corner."""
                top = (slot + 1) * 80 * 3
                return [(column, row) for row in range(240) for column in range(402 * 3)
                        if matches(pixel(column, top + row))]

            def columns(pixels):
                return [column for column, _ in pixels]

            def rows(pixels):
                return [row for _, row in pixels]

            # A line of the 40 point system font is between 47 and 49 points high.
            number, date, filled, under, through, sum_, markdown = range(7)
            # The formatted number and the date: the date's string is the longer one.
            for slot, low, high in ((number, 165, 200), (date, 320, 390)):
                text = found(slot, black)
                self.assertGreater(len(text), 500, slot)
                self.assertLess(min(columns(text)), 4 * 3, slot)
                self.assertTrue(low * 3 < max(columns(text)) < high * 3, (slot, max(columns(text))))
                self.assertLess(max(rows(text)), 49 * 3, slot)
            # The background fills the line's height between the two words; the offset word stands higher.
            background = found(filled, red)
            left, right = min(columns(background)), max(columns(background))
            self.assertTrue(40 * 3 < left < right < 160 * 3, (left, right))
            self.assertGreater(max(rows(background)) - min(rows(background)), 47 * 3)
            words = found(filled, black)
            self.assertLess(max(row for column, row in words if column > right),
                            max(row for column, row in words if column < left) - 6)
            # A line under and a line through, each in its color, at its own height, and solid.
            for slot, color, other, low, high in ((under, green, blue, 35, 48), (through, blue, green, 20, 35)):
                line = found(slot, color)
                self.assertTrue(line, slot)
                self.assertTrue(low * 3 <= min(rows(line)) and max(rows(line)) < high * 3, (slot, set(rows(line))))
                self.assertEqual(len(set(columns(line))), max(columns(line)) - min(columns(line)) + 1, slot)
                self.assertGreater(len(found(slot, black)), 500, slot)
                self.assertGreater(max(columns(line)), max(columns(found(slot, black))) - 6)
                self.assertEqual(found(slot, other), [], slot)
            # Only the second part of the sum is red.
            self.assertGreater(min(columns(found(sum_, red))), max(columns(found(sum_, black))))
            # The Markdown's link is in the tint, after its bold word, and its marks are not shown.
            self.assertGreater(min(columns(found(markdown, link))), max(columns(found(markdown, black))))
            self.assertLess(max(columns(found(markdown, link))), 250 * 3)

    def test_swiftui_divider_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-divider-picture-") as scratch:
            executable = Path(scratch) / "divider-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIDividerPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            watched = WatchedSession(self, scratch)
            watched.command("install", "divider-picture", executable)
            session = watched.command("run", "divider-picture", "--appearance", "light").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                watched.command("clock")
                image = Path(scratch) / "divider.png"
                watched.command("screenshot", "-o", str(image))
            finally:
                os.kill(pid, signal.SIGKILL)
            pixel = png_pixels(image.read_bytes())
            white = (255, 255, 255)
            # One pixel across each line has the recorded color (SwiftUI/Appearance/light_divider_white_ground).
            across = [pixel(201 * 3, row) for row in range(100 * 3, 200 * 3)]
            self.assertEqual([color for color in across if color != white], [(198, 198, 200)])
            down = [pixel(column, 250 * 3) for column in range(402 * 3)]
            self.assertEqual([color for color in down if color != white], [(198, 198, 200)])

    def test_swiftui_tab_bar_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-tab-bar-picture-") as scratch:
            executable = Path(scratch) / "tab-bar-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITabBarPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def nodes(node):
                yield node
                for child in node["children"]:
                    yield from nodes(child)

            def inside(pixel, frame, inset=0):
                x, y, width, height = frame
                return [pixel(column, row)
                        for row in range(round((y + inset) * 3), round((y + height - inset) * 3))
                        for column in range(round(x * 3), round((x + width) * 3))]

            def close(color, expected):
                return all(abs(a - b) <= 24 for a, b in zip(color, expected))

            command("install", "tab-bar-picture", executable)
            for style, title, tinted, plate in (("light", (25, 25, 25), (0, 126, 245), (251, 251, 255)),
                                                ("dark", (243, 243, 243), (27, 172, 255), (25, 25, 25))):
                with self.subTest(style):
                    session = command("run", "tab-bar-picture", "--appearance", style).strip()
                    pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
                    try:
                        def loaded(tree):
                            strings = {node["text"]["string"] for node in tree_nodes(tree) if node.get("text")}
                            self.assertEqual(strings, {"3", "Home", "Profile", "Saved", "Search"})

                        settled_screen(command, loaded)
                        tree = list(nodes(json.loads(command("tree"))))
                        image = Path(scratch) / f"{style}.png"
                        command("screenshot", "-o", str(image))
                    finally:
                        os.kill(pid, signal.SIGKILL)
                    pixel = png_pixels(image.read_bytes())
                    frames = {}
                    for node in tree:
                        if node.get("text"):
                            frames.setdefault(node["text"]["string"], []).append(node["rootFrame"])
                    self.assertEqual(sorted(frames), ["3", "Home", "Profile", "Saved", "Search"])
                    for name in ("Home", "Search", "Saved", "Profile"):
                        colors = inside(pixel, frames[name][0])
                        expected, other = (tinted, title) if name == "Home" else (title, tinted)
                        self.assertGreater(sum(close(color, expected) for color in colors), 8, name)
                        self.assertEqual(sum(close(color, other) for color in colors), 0, name)
                    # The badge's text is white, on the red of its shape; the corners lie outside that shape.
                    digit = inside(pixel, frames["3"][0], inset=4)
                    self.assertGreater(sum(close(color, (255, 255, 255)) for color in digit), 8)
                    self.assertGreater(sum(color[0] > 200 and color[1] < 100 for color in digit), 8)
                    # A title's label stands 39 points below the top of the bar, which is 62 high.
                    top = frames["Home"][0][1] - 39
                    for y in (top + 3, top + 59):
                        self.assertTrue(close(pixel(201 * 3, round(y * 3)), plate), pixel(201 * 3, round(y * 3)))
                        self.assertLessEqual(max(abs(a - b) for a, b in zip(pixel(201 * 3, round(y * 3)), plate)), 2)
                    # Above the bar the white content is darkened, softly, and farther up it is not.
                    near, farther, clear = (pixel(201 * 3, round((top - above) * 3))[0] for above in (3, 20, 60))
                    self.assertTrue(225 < near < farther < 255, (near, farther, clear))
                    self.assertEqual(clear, 255)

    def _compile_app_storage_app(self, source, scratch):
        executable = Path(scratch) / Path(source).stem
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        compiled = subprocess.run(
            [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
             "-parse-as-library", *flags["swiftc_flags"], str(HERE / source),
             *flags["link_flags"], "-o", str(executable)],
            capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(compiled.returncode, 0, compiled.stderr)
        return executable

    def test_swiftui_app_storage_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-storage-") as scratch:
            executable = self._compile_app_storage_app("SwiftUIAppStoragePicture.swift", scratch)
            watched = WatchedSession(self, scratch)
            command = watched.command

            def nodes(node):
                yield node
                for child in node["children"]:
                    yield from nodes(child)

            def read():
                return {element["label"]: element["frame"]
                        for node in nodes(json.loads(command("tree")))
                        for element in node.get("accessibilityElements", []) if element["label"]}

            def tap(labels, label):
                x, y, width, height = labels[label]
                watched.begin_step()
                command("tap", f"{x + width / 2},{y + height / 2}")
                watched.rest()
                return read()

            def inked(pixel, frame):
                x, y, width, height = frame
                # Black text and the tinted titles of buttons alike differ from white in some channel.
                return sum(min(pixel(column, row)[:3]) < 200
                           for row in range(round(y * 3), round((y + height) * 3))
                           for column in range(round(x * 3), round((x + width) * 3)))

            def drawn(labels, *expected):
                image = Path(scratch) / "screen.png"
                command("screenshot", "-o", str(image))
                pixel = png_pixels(image.read_bytes())
                for label in expected:
                    self.assertIn(label, labels)
                    self.assertGreater(inked(pixel, labels[label]), 30, label)
                # The texts and buttons stand one below another in their written order.
                tops = [labels[label][1] for label in expected]
                self.assertEqual(tops, sorted(tops))

            watched.launch("app-storage", executable)
            try:
                watched.rest()
                # A second reading of an unchanged screen brings the accessibility client.
                command("tree")
                watched.rest()
                command("tree")
                watched.rest()
                labels = read()
                drawn(labels, "values false 7 2.5 low nil", "converted 5 2 low 31",
                      "stored absent absent absent absent absent 31", "others 3 true 1.5",
                      "read 1.0 1 nil", "forms absent absent absent", "early 5 5", "scene 1", "row 3", "scoped 8",
                      "Write", "Outside", "Twin", "Erase", "dotted 4 absent")
                before = watched.evaluations()
                self.assertGreater(before, 0)
                labels = tap(labels, "Write")
                # The parent is evaluated again, and the row twice for its new store object, then no more
                # (golden SwiftUI/AppStorage/argument_store_changes).
                self.assertEqual(watched.evaluations(), before + 2)
                drawn(labels, "values true 41 2.75 high 1", "converted 5 2 low 31",
                      "stored 1 41 2.75 high 1 31", "others 3 true 1.5", "read 9.0 2 /n/x",
                      "forms 9.0 [8, 7] /n/x", "early 5 5", "Write")
                labels = tap(labels, "Outside")
                drawn(labels, "values true 50 2.75 high 1", "stored 1 50 2.75 high 1 31")
                # A scene's store built anew for each evaluation of the app's body: the app comes to rest.
                labels = tap(labels, "scene 1")
                drawn(labels, "scene 2")
                labels = tap(labels, "scene 2")
                drawn(labels, "scene 3")
                # With a store built anew for each view value the screen comes to rest and follows writes.
                labels = tap(labels, "row 3")
                drawn(labels, "row 4")
                labels = tap(labels, "scoped 8")
                drawn(labels, "row 4", "scoped 9")
                # Another object of the same suite is heard for a plain key (golden SwiftUI/AppStorage/
                # unheard_change_written_back) and not for a dotted one, which shows what it last heard of though
                # the view is evaluated again (golden SwiftUI/AppStorage/outside_changes).
                labels = tap(labels, "Twin")
                drawn(labels, "values true 60 2.75 high 1", "stored 1 60 2.75 high 1 31", "dotted 4 61")
                labels = tap(labels, "Erase")
                drawn(labels, "values true 60 2.75 high nil", "stored 1 60 2.75 high absent 31")
            finally:
                os.kill(watched.pid, signal.SIGTERM)

    def test_swiftui_app_storage_in_a_session_that_never_rests(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-storage-endless-") as scratch:
            executable = self._compile_app_storage_app("SwiftUIAppStorageEndless.swift", scratch)
            watched = WatchedSession(self, scratch)
            try:
                with self.assertRaisesRegex(AssertionError, r"never came to rest: \d+ evaluations in one step"):
                    watched.launch("endless", executable)
                    watched.rest()
            finally:
                if watched.pid is not None:
                    os.kill(watched.pid, signal.SIGKILL)

    def test_swiftui_text_fields_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-fields-") as scratch:
            executable = Path(scratch) / "text-fields"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITextFieldPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def nodes(node):
                yield node
                for child in node["children"]:
                    yield from nodes(child)

            def read():
                tree = list(nodes(json.loads(command("tree"))))
                fields = [node for node in tree if node["class"] == "UITextField"]
                elements = [element for node in tree for element in node.get("accessibilityElements", [])]
                labels = [element["label"] for element in elements if element["label"]]
                return fields, elements, labels

            def shot(name):
                image = Path(scratch) / f"{name}.png"
                command("screenshot", "-o", str(image))
                return png_pixels(image.read_bytes())

            def inked(pixel, frame, level, inset=0):
                x, y, width, height = frame
                return sum(max(pixel(column, row)[:3]) < level
                           for row in range(round((y + inset) * 3), round((y + height - inset) * 3))
                           for column in range(round((x + inset) * 3), round((x + width - inset) * 3)))

            def center(frame):
                return f"{frame[0] + frame[2] / 2},{frame[1] + frame[3] / 2}"

            command("install", "text-fields", executable)
            session = command("run", "text-fields").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                def loaded(tree):
                    self.assertEqual(sum(node["class"] == "UITextField" for node in tree_nodes(tree)), 3)

                settled_screen(command, loaded)
                # A second reading of an unchanged screen brings the accessibility client.
                command("tree")
                command("tree")

                def resting():
                    fields, elements, labels = read()
                    self.assertEqual(len(fields), 3)
                    name, mail, secret = [node["rootFrame"] for node in fields]
                    self.assertEqual([frame[0] for frame in (name, mail, secret)], [20, 20, 20])
                    self.assertEqual([frame[2] for frame in (name, mail, secret)], [362, 362, 362])
                    self.assertEqual(mail[3], 34)
                    entries = [(element["value"], element["traits"]) for element in elements
                               if element["traits"] in (262144, 2359296, 17039360)]
                    self.assertEqual(entries, [("Name", 262144), ("you@example.org", 262144),
                                               ("first\nsecond", 262144), ("Password", 17039360)])
                    self.assertIn("focus none", labels)
                    pixel = shot("rest")
                    # Placeholders are gray, typed text darker; the vertical field has two lines.
                    for frame in (name, mail, secret):
                        self.assertGreater(inked(pixel, frame, 230, inset=2), 30)
                        self.assertEqual(inked(pixel, frame, 100, inset=2), 0)
                    notes = next(element["frame"] for element in elements if element["value"] == "first\nsecond")
                    half = notes[3] / 2
                    for top in (notes[1], notes[1] + half):
                        self.assertGreater(inked(pixel, [notes[0], top, notes[2], half], 100), 30)
                    # The rounded border: a line along the top of the second field and of no other.
                    middle = round((mail[0] + mail[2] / 2) * 3)
                    self.assertLess(pixel(middle, round(mail[1] * 3))[0], 240)
                    self.assertEqual(pixel(middle, round(name[1] * 3))[0], 255)
                    keys = pixel(201 * 3, 700 * 3)[:3]
                    return name, mail, secret, keys

                name, mail, secret, keys = eventually(resting)

                command("tap", center(name))

                def name_focused():
                    fields, elements, labels = read()
                    self.assertIn("focus name", labels)
                    self.assertEqual([element["traits"] for element in elements if element["value"] == "Name"], [2359296])

                eventually(name_focused)
                command("type", "Ada")

                def name_typed():
                    fields, elements, labels = read()
                    self.assertIn("submits 0 Ada ", labels)
                    self.assertEqual([element["value"] for element in elements if element["traits"] == 2359296], ["Ada"])
                    pixel = shot("typed")
                    self.assertGreater(inked(pixel, fields[0]["rootFrame"], 100), 30)
                    self.assertNotEqual(pixel(201 * 3, 700 * 3)[:3], keys, "no keyboard")

                eventually(name_typed)
                command("tap", center(mail))

                def mail_focused():
                    fields, elements, labels = read()
                    self.assertIn("focus mail", labels)

                eventually(mail_focused)
                command("type", "x\n")

                def submitted():
                    fields, elements, labels = read()
                    # The return key runs the action and takes the focus and the keyboard away.
                    self.assertIn("submits 1 Ada x", labels)
                    self.assertIn("focus none", labels)
                    self.assertEqual([element for element in elements if element["traits"] == 2359296], [])
                    pixel = shot("returned")
                    self.assertEqual(pixel(201 * 3, 700 * 3)[:3], keys, "the keyboard stayed")

                eventually(submitted)
                command("tap", center(secret))
                command("type", "pw")

                def secret_typed():
                    fields, elements, labels = read()
                    self.assertEqual([element["value"] for element in elements if element["traits"] == 19136512],
                                     ["\u2022\u2022"])
                    secret = fields[2]["rootFrame"]
                    self.assertEqual(secret[3], 22)
                    pixel = shot("secret")
                    self.assertGreater(inked(pixel, secret, 100), 30)
                    # Two dots: nothing is inked farther along the field.
                    self.assertEqual(inked(pixel, [secret[0] + 60, secret[1], secret[2] - 60, secret[3]], 100), 0)

                eventually(secret_typed)

                def blue(pixel, frame):
                    x, y, width, height = frame
                    return sum(pixel(column, row)[2] > 200 and pixel(column, row)[0] < 80
                               for row in range(round(y * 3), round((y + height) * 3))
                               for column in range(round(x * 3), round((x + width) * 3)))

                def written_traits():
                    fields, elements, labels = read()
                    # The written traits join the field's own.
                    long = [element for element in elements if element["value"] == "one\ntwo"]
                    self.assertEqual([element["traits"] for element in long], [262144 | 65536])
                    frame = long[0]["frame"]
                    self.assertEqual(frame[3], 40)
                    self.assertEqual(blue(shot("long"), frame), 0)
                    return frame

                frame = eventually(written_traits)

                command("tap", center(frame))
                # An insertion point stands after the typed text, which is on the last line shown.
                command("type", "\nthree")

                def typed_on():
                    fields, elements, labels = read()
                    pixel = shot("long-typed")
                    self.assertGreater(blue(pixel, frame), 60)
                    self.assertGreater(inked(pixel, [frame[0], frame[1] + 18, frame[2], frame[3] - 18], 100), 30)

                eventually(typed_on)
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_text_fields_over_passes(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-field-state-") as scratch:
            executable = Path(scratch) / "text-field-state"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITextFieldState.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            fonts = dict(os.environ,
                         NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                         NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def run(section):
                return subprocess.run([executable, section], env=fonts, capture_output=True, text=True,
                                      timeout=HANG_LIMIT)

            for section in ("list", "vertical", "bordered", "search-text"):
                with self.subTest(section):
                    result = run(section)
                    self.assertEqual(result.returncode, 0, result.stderr)
            # The search field submits nothing, so an action for it stops the app by name.
            stopped = run("search-action")
            self.assertNotEqual(stopped.returncode, 0)
            self.assertIn("View.onSubmit(of:_:)", stopped.stderr)

    def test_swiftui_text_modifiers_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-picture-") as scratch:
            executable = Path(scratch) / "text-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITextPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "text-picture", executable)
            session = command("run", "text-picture").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                time.sleep(2)
                image = Path(scratch) / "text.png"
                command("screenshot", "-o", str(image))
            finally:
                os.kill(pid, signal.SIGKILL)
            pixel = png_pixels(image.read_bytes())

            def found(row, matches):
                """The pixels of a row that match, as (column, row) in points from its top left corner."""
                return [(column / 3, line / 3)
                        for line in range(360)
                        for column in range(1200)
                        if matches(pixel(column, (row + 1) * 360 + line))]

            def bands(points):
                """The runs of rows that hold a point, each as its first row and the row after its last."""
                result = []
                for row in sorted({round(y * 3) for _, y in points}):
                    if result and row == result[-1][1]:
                        result[-1][1] = row + 1
                    else:
                        result.append([row, row + 1])
                return [(first / 3, end / 3) for first, end in result]

            def ink(color):
                return max(color[:3]) < 100

            def red(color):
                return color[0] > 200 and color[1] < 100 and color[2] < 100

            def blue(color):
                return color[2] > 200 and color[0] < 100

            def yellow(color):
                return color[0] > 200 and color[1] > 200 and color[2] < 100

            def extent(points):
                xs = [x for x, _ in points]
                return min(xs), max(xs) + 1 / 3

            # A 40 point line of the system font is about 48 points high, its baseline 38 points down.
            for name, row, color, low, high in (("underline", 0, red, 39, 47), ("strikethrough", 1, blue, 22, 32)):
                with self.subTest(name):
                    drawn = found(row, color)
                    (band,) = bands(drawn)
                    self.assertTrue(low <= band[0] < band[1] <= high and 2 <= band[1] - band[0] <= 4, band)
                    words = found(row, ink)
                    self.assertGreater(len(words), 100)
                    # The line runs under the words from their start to their end.
                    self.assertAlmostEqual(extent(drawn)[0], extent(words)[0], delta=5)
                    self.assertAlmostEqual(extent(drawn)[1], extent(words)[1], delta=5)
            with self.subTest("trailing spaces and kerned glyphs"):
                # The yellow boxes are the two texts' frames; the first row is above the others.
                columns = sorted({round(x * 3) for x, _ in found(-1, yellow)})
                split = next(i for i in range(1, len(columns)) if columns[i] - columns[i - 1] > 30)
                spaced = (columns[0] / 3, (columns[split - 1] + 1) / 3)
                kerned = (columns[split] / 3, (columns[-1] + 1) / 3)
                # The underline stops with the letters, well short of the spaces' end.
                underline = extent(found(-1, red))
                # The status bar's ink is above the row's padding.
                black = [(x, y) for x, y in found(-1, ink) if y > 60]
                letters = extent([(x, y) for x, y in black if x < spaced[1]])
                self.assertAlmostEqual(underline[1], letters[1], delta=5)
                self.assertGreater(spaced[1] - underline[1], 40)
                # The last glyph is whole: after it comes the kerning of 4 points that the frame holds.
                words = extent([(x, y) for x, y in black if x >= kerned[0]])
                self.assertTrue(2 < kerned[1] - words[1] < 7, (words, kerned))
            with self.subTest("two of three lines, apart by the spacing"):
                first, second = bands(found(2, ink))
                self.assertTrue(first[1] <= 48 and 68 <= second[0] and second[1] <= 116, (first, second))
            with self.subTest("trailing lines, each underlined"):
                drawn = found(3, red)
                first, second = bands(drawn)
                upper, lower = (extent([(x, y) for x, y in drawn if top <= y < end]) for top, end in (first, second))
                self.assertAlmostEqual(second[0] - first[0], 48, delta=1)
                self.assertGreater(upper[0] - lower[0], 100)
                self.assertAlmostEqual(upper[1], lower[1], delta=1)
            with self.subTest("a cut line"):
                points = found(4, ink)
                left, right = extent(points)
                self.assertTrue(left < 5 and 100 < right <= 150, (left, right))
                self.assertTrue(all(y < 48 for _, y in points))
                # The last thing drawn is the ellipsis, low on the line.
                last = [y for x, y in points if x > right - 3]
                self.assertTrue(min(last) > 28 and max(last) < 40, (min(last), max(last)))
            with self.subTest("a scaled line"):
                points = found(5, ink)
                left, right = extent(points)
                self.assertTrue(left < 5 and 140 < right <= 150, (left, right))
                self.assertLess(max(y for _, y in points), 25)

    def test_swiftui_transitions_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-transition-picture-") as scratch:
            executable = Path(scratch) / "transition-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITransitionPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "transition-picture", executable)
            session = command("run", "transition-picture").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                time.sleep(2)
                image = Path(scratch) / "picture.png"
                command("screenshot", "-o", str(image))
            finally:
                os.kill(pid, signal.SIGKILL)
            pixel = png_pixels(image.read_bytes())

            def check(name, frame, color, text):
                x, y, width, height = frame
                # Just inside the corners, and just outside each side.
                for column, row in ((x + 2, y + 2), (min(x + width - 2, 400), y + height - 2)):
                    found = pixel(round(column * 3), round(row * 3))
                    self.assertLessEqual(max(abs(a - b) for a, b in zip(found, color)), 3, (name, found))
                for column, row in ((x - 2, y + height / 2), (x + width + 2, y + height / 2),
                                    (x + width / 2, y - 2), (x + width / 2, y + height + 2)):
                    if 0 <= column < 402:
                        found = pixel(round(column * 3), round(row * 3))
                        self.assertGreater(max(abs(a - b) for a, b in zip(found, color)), 40, (name, found))
                # The text's ink, darker than the ground, stands about the middle of its block.
                dark = [(column, row)
                        for row in range(round(y * 3), round((y + height) * 3))
                        for column in range(round(x * 3), min(round((x + width) * 3), 1206))
                        if sum(pixel(column, row)[:3]) < sum(color) - 100]
                self.assertGreater(len(dark), 20, (name, text))
                middle = (min(c for c, _ in dark) + max(c for c, _ in dark)) / 6
                self.assertAlmostEqual(middle, x + width / 2, delta=4, msg=(name, "text"))

            check("opacity", (150, 100, 200, 40), (255, 127, 127), "Fades")
            check("move", (50, 160, 200, 40), (0, 255, 0), "Moves")
            check("scale", (200, 230, 100, 20), (0, 255, 255), "Scales")
            check("push", (150, 300, 200, 40), (255, 191, 127), "Pushed")
            check("leaving", (250, 340, 200, 40), (255, 0, 255), "Leaves")
            check("combined", (50, 400, 200, 40), (255, 255, 127), "Slides")
            check("animation modifier", (250, 520, 200, 40), (255, 0, 0), "Alone")
            check("faded", (250, 580, 200, 40), (127, 127, 255), "Faint")
            check("scaled", (150, 650, 100, 20), (0, 255, 0), "Small")
            # A view leaving an overlay stays above what it lay on.
            self.assertEqual(tuple(pixel(245 * 3, 465 * 3)[:3]), (128, 128, 128))
            self.assertEqual(tuple(pixel(345 * 3, 465 * 3)[:3]), (0, 0, 255))

    def test_swiftui_transition_lifetimes(self):
        with tempfile.TemporaryDirectory(prefix="nashi-transition-lifetimes-") as scratch:
            executable = Path(scratch) / "transition-lifetimes"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITransitionLifetimes.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            for given in ("nan-scale", "infinite-anchor"):
                with self.subTest(given):
                    run = subprocess.run([executable, given], capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertNotEqual(run.returncode, 0)
                    self.assertIn("AnyTransition.scale(scale:anchor:) with a value that is not finite", run.stderr)

    def test_swiftui_toolbar_widths_match_recording(self):
        app = REPOSITORY / "Tests/ToolbarWidthsApp"
        recorded = json.loads((app / "recorded-trees.json").read_bytes())["steps"]
        self.assertEqual(len(recorded), 30)
        # The 1/3 point that a system symbol in a shared shape differs by (SwiftUI/Toolbars gaps) and no more.
        tolerance = 0.4

        def nodes(tree):
            if not tree["isHidden"]:
                yield tree
                for child in tree.get("children", []):
                    yield from nodes(child)

        def shapes(tree):
            """The outermost views of a bar's height in the navigation bar's row or the bottom toolbar's."""
            found = [node["rootFrame"] for node in nodes(tree)
                     if any(abs(node["rootFrame"][1] - top) < 0.5 and abs(node["rootFrame"][3] - height) < 0.5
                            for top, height in ((62, 44), (798, 48)))
                     # Narrower than the window, and not iOS's own view around items cut by spacers.
                     and node["rootFrame"][2] < 402 and node["rootFrame"][2] != 346]
            spans = sorted({(round(y), round(x, 2), round(x + width, 2)) for x, y, width, _ in found if width > 0})
            return [span for span in spans
                    if not any(other != span and other[0] == span[0] and other[1] <= span[1] + tolerance
                               and other[2] >= span[2] - tolerance for other in spans)]

        def elements(tree):
            return [element for node in nodes(tree) for element in node.get("accessibilityElements") or []]

        with tempfile.TemporaryDirectory(prefix="nashi-toolbar-widths-") as scratch:
            source = Path(scratch) / "app"
            shutil.copytree(app / "src", source, ignore=shutil.ignore_patterns(".build"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            session = command("run", str(source)).strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                for screen, step in enumerate(recorded):
                    if screen:
                        button, = [element["frame"] for element in elements(recorded[screen - 1]["tree"])
                                   if element["label"] == "Next"]
                        command("tap", f"{button[0] + button[2] / 2},{button[1] + button[3] / 2}",
                                "--session", session)
                    tree = json.loads(command("tree", "--session", session, "--json"))
                    frames = [node["rootFrame"] for node in nodes(tree)]
                    report, = {element["label"] for element in elements(step["tree"])
                               if (element["label"] or "").startswith("b0 ")}
                    labels = {}
                    for entry in report.split("; "):
                        name, *frame = entry.rsplit(" ", 4)
                        if not name.startswith("ruler "):
                            labels[name] = [float(value) for value in frame]
                    expected, got = shapes(step["tree"]), shapes(tree)
                    if screen == 29:
                        # Titles too long for the navigation bar go into an overflow menu on iOS (gaps).
                        del labels["lead"], labels["trail"]
                        expected, got = ([span for span in spans if span[0] == 798] for spans in (expected, got))
                    for name, label in labels.items():
                        with self.subTest(screen=screen, label=name):
                            self.assertTrue(any(all(abs(a - b) <= tolerance for a, b in zip(frame, label))
                                                for frame in frames), label)
                    with self.subTest(screen=screen, shapes=True):
                        self.assertEqual(len(got), len(expected), (got, expected))
                        for mine, theirs in zip(got, expected):
                            self.assertEqual(mine[0], theirs[0], (got, expected))
                            self.assertAlmostEqual(mine[1], theirs[1], delta=tolerance, msg=(got, expected))
                            self.assertAlmostEqual(mine[2], theirs[2], delta=tolerance, msg=(got, expected))
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_toolbar_picture_and_taps(self):
        with tempfile.TemporaryDirectory(prefix="nashi-toolbar-picture-") as scratch:
            executable = Path(scratch) / "toolbar-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIToolbarPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args, extra=None):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch,
                                        env=dict(environment, **(extra or {})),
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def picture(session, name):
                image = Path(scratch) / f"{name}.png"
                command("screenshot", "-o", str(image), "--session", session)
                pixel = png_pixels(image.read_bytes())
                return lambda x, y: tuple(pixel(round(x * 3), round(y * 3))[:3])

            def inked(pixel, frame, background):
                x, y, width, height = frame
                return sum(max(abs(a - b) for a, b in zip(pixel(x + column / 3, y + row / 3), background)) > 60
                           for row in range(int(height * 3)) for column in range(int(width * 3)))

            def near(color, expected):
                return max(abs(a - b) for a, b in zip(color, expected)) <= 2

            def ran(session):
                log = (Path(scratch) / ".nashi/sessions" / session / "output.log").read_text()
                return [line[4:] for line in log.splitlines() if line.startswith("ran ")]

            def tap(session, x, y):
                before = len(ran(session))
                command("tap", f"{x},{y}", "--session", session)
                time.sleep(0.5)
                return ran(session)[before:]

            def launch():
                session = command("run", "toolbar-picture").strip()
                pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
                time.sleep(2)
                return session, pid

            plate, white, blue = (251, 251, 255), (255, 255, 255), (0, 64, 191)
            # The frames of the labels: 16 points inside their shapes, which start 16 points from the
            # leading edge of the bar and 28 from the edge of the bottom, where the middle one of three is
            # centred. The trailing shape ends with the overflow button, 46 wide and 8 after its neighbor,
            # whose label stands 11 inside.
            texts = {"Cancel": (32, 74, 53, 20), "Middle": (176, 74, 50, 20), "Done": (280, 74, 41, 20),
                     "Left": (44, 812, 29, 20), "Off": (189.5, 812, 23, 20), "Switch": (308, 812, 50, 20)}
            command("install", "toolbar-picture", executable)
            session, pid = launch()
            try:
                pixel = picture(session, "full")
                for name, frame in texts.items():
                    under = white if name == "Middle" else plate
                    self.assertGreater(inked(pixel, frame, under), 20, name)
                    # Nothing of the label lies beside its frame.
                    beside = (frame[0] - 6, frame[1], 5, frame[3])
                    self.assertEqual(inked(pixel, beside, under), 0, name)
                # The overflow button's mark.
                self.assertGreater(inked(pixel, (350, 74, 26, 20), plate), 20)
                # Each shape's plate, just inside its ends: two in the bar and three at the bottom.
                for point in ((20, 84), (97, 84), (274, 84), (382, 84), (32, 822), (80, 822), (178, 822),
                              (224, 822), (299, 822), (370, 822)):
                    self.assertTrue(near(pixel(*point), plate), (point, pixel(*point)))
                # The soft shadow under a shape darkens the white content, and not far from it.
                self.assertTrue(225 < pixel(56, 849)[0] < 255, pixel(56, 849))
                self.assertEqual(pixel(201, 400), white)

                for name, point in (("cancel", (56, 84)), ("middle", (201, 84)), ("done", (300, 84)),
                                    ("left", (56, 822))):
                    self.assertEqual(tap(session, *point), [name], name)
                # A disabled button, the content and the space between two items run nothing.
                for point in ((190, 822), (120, 822), (130, 84)):
                    self.assertEqual(tap(session, *point), [], point)

                self.assertEqual(tap(session, 334, 822), ["switch"])
                pixel = picture(session, "hidden")
                self.assertEqual(inked(pixel, texts["Done"], white), 0)
                self.assertEqual(pixel(20, 84), white)
                self.assertEqual(tap(session, 300, 84), [])
                self.assertEqual(tap(session, 56, 822), ["left"])
            finally:
                os.kill(pid, signal.SIGKILL)

            environment["NASHI_TOOLBAR_SCREEN"] = "banner"
            session, pid = launch()
            try:
                pixel = picture(session, "banner")
                for point in ((201, 5), (100, 70), (100, 112)):
                    self.assertTrue(near(pixel(*point), blue), (point, pixel(*point)))
                self.assertEqual(pixel(201, 140), white)
                self.assertGreater(inked(pixel, (350, 74, 30, 20), plate), 20)
            finally:
                os.kill(pid, signal.SIGKILL)

            # Outside a stack the bar is 48 high at the end of the safe area, its shape in the middle.
            environment["NASHI_TOOLBAR_SCREEN"] = "lone"
            session, pid = launch()
            try:
                pixel = picture(session, "lone")
                self.assertGreater(inked(pixel, (185, 806, 32, 20), plate), 20)
                for point in ((201, 796), (201, 836), (175, 816), (227, 816)):
                    self.assertTrue(near(pixel(*point), plate), (point, pixel(*point)))
                self.assertTrue(225 < pixel(201, 843)[0] < 255, pixel(201, 843))
                self.assertEqual(pixel(100, 816)[0] > 240, True, pixel(100, 816))
                self.assertEqual(pixel(201, 400), white)
                self.assertEqual(tap(session, 201, 816), ["solo"])
                self.assertEqual(tap(session, 100, 816), [])
            finally:
                os.kill(pid, signal.SIGKILL)

            # A hidden bottom bar outside a stack is neither drawn nor tapped, on either side of its toolbar.
            for screen in ("lone-hidden-inside", "lone-hidden-around"):
                environment["NASHI_TOOLBAR_SCREEN"] = screen
                session, pid = launch()
                try:
                    pixel = picture(session, screen)
                    for point in ((201, 796), (201, 816), (201, 836), (201, 843)):
                        self.assertEqual(pixel(*point), white, (screen, point))
                    self.assertEqual(tap(session, 201, 816), [], screen)
                finally:
                    os.kill(pid, signal.SIGKILL)

            # A title does not show over a list whose navigation bar is hidden: not one pixel differs.
            tops = []
            for screen in ("hidden-list", "hidden-list-untitled"):
                environment["NASHI_TOOLBAR_SCREEN"] = screen
                session, pid = launch()
                try:
                    pixel = picture(session, screen)
                    tops.append([pixel(x / 3, y / 3) for y in range(0, 900, 2) for x in range(0, 1206, 2)])
                finally:
                    os.kill(pid, signal.SIGKILL)
            self.assertGreater(len(set(tops[1])), 2)
            self.assertEqual(sum(a != b for a, b in zip(*tops)), 0)

            # The modifiers inside a tab reach the bar of the stack around the tab view.
            environment["NASHI_TOOLBAR_SCREEN"] = "tabbed"
            session, pid = launch()
            try:
                pixel = picture(session, "tabbed")
                for point in ((100, 70), (100, 112)):
                    self.assertTrue(near(pixel(*point), blue), (point, pixel(*point)))
                self.assertEqual(pixel(100, 130), white)
            finally:
                os.kill(pid, signal.SIGKILL)

            # A keyboard item traps when a keyboard comes up, inside a stack and outside every one.
            for screen, bottom in (("typing", 816), ("typing-stacked", 822)):
                environment["NASHI_TOOLBAR_SCREEN"] = screen
                session, pid = launch()
                try:
                    self.assertEqual(ran(session), [], screen)
                    # The app may end before it answers the tap.
                    subprocess.run([REPOSITORY / "nashi", "tap", f"201,{bottom}", "--session", session],
                                   cwd=scratch, env=environment, capture_output=True, timeout=HANG_LIMIT)
                    time.sleep(0.5)
                    log = (Path(scratch) / ".nashi/sessions" / session / "output.log").read_text()
                    # The window ends the editing of a field inside it, against its will only when forced.
                    self.assertIn("ran ended false true true false\n", log, screen)
                    self.assertIn("ran type\n", log, screen)
                    self.assertIn("unimplemented API reached: ToolbarItemPlacement.keyboard (", log, screen)
                finally:
                    with contextlib.suppress(ProcessLookupError):
                        os.kill(pid, signal.SIGKILL)

    def test_swiftui_view_effects_picture_and_taps(self):
        with tempfile.TemporaryDirectory(prefix="nashi-view-effects-") as scratch:
            executable = Path(scratch) / "view-effects"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIViewEffects.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "view-effects", executable)
            session = command("run", "view-effects").strip()
            latest = Path(scratch) / ".nashi/sessions" / session
            pid = int((latest / "pid").read_text())
            try:
                time.sleep(2)
                image = Path(scratch) / "effects.png"
                command("screenshot", "-o", str(image))
                pixel = png_pixels(image.read_bytes())

                # The points are those of the app, at the device's scale of 3.
                def at(x, y):
                    return pixel(x * 3, y * 3)

                def inked(color, x, y, width, height):
                    return any(at(i, j) == color for i in range(x, x + width) for j in range(y, y + height))

                green, red, white, black = (0, 255, 0), (255, 0, 0), (255, 255, 255), (0, 0, 0)
                self.assertEqual([at(40, 120), at(15, 120), at(65, 120)], [green, white, white], "clipped")
                self.assertEqual([at(120, 120), at(102, 102)], [green, white], "clipShape")
                self.assertEqual([at(190, 110), at(230, 150), at(230, 110)], [green, red, white], "shadow")
                self.assertTrue(inked(black, 260, 100, 80, 36), "shadowed text")
                self.assertTrue(inked(red, 260, 160, 80, 36), "shadow of the text")
                self.assertEqual([at(22, 202), at(18, 202)], [green, white], "scaleEffect")
                self.assertEqual([at(130, 205), at(95, 240)], [green, white], "rotationEffect")
                self.assertEqual(at(200, 220), (153, 102, 204), "brightness")
                self.assertEqual(at(260, 220), (54, 54, 54), "saturation")
                self.assertEqual([at(70, 330), at(25, 305)], [green, white], "position")
                self.assertEqual(at(170, 330), green, "zIndex")
                # Left of the frame the text has without the scale.
                self.assertTrue(inked(black, 232, 280, 26, 64), "scaled text")
                self.assertTrue(inked((52, 199, 89), 300, 690, 70, 60), "control under an effect in a list row")
                self.assertTrue(inked((52, 199, 89), 300, 800, 70, 60), "control in a list under an effect")
                for point in ("70,450", "165,405", "275,405", "60,550", "220,550", "330,550",
                              "50,620", "110,620", "170,620", "260,620", "233,593", "325,605", "375,640",
                              "45,385", "22,362"):
                    command("tap", point)
                events = [line for line in (latest / "output.log").read_text().splitlines() if line.startswith("effect ")]
                self.assertEqual(events, ["effect behind", "effect scaled within", "effect scaled without",
                                          "effect raised", "effect last", "effect placed back",
                                          "effect placed front", "effect placed in a frame",
                                          "effect shaped", "effect shaped"])
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_view_effects_put_around_text_fields(self):
        with tempfile.TemporaryDirectory(prefix="nashi-view-effect-fields-") as scratch:
            executable = Path(scratch) / "view-effect-fields"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIViewEffectsFields.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "view-effect-fields", executable)
            session = command("run", "view-effect-fields").strip()
            latest = Path(scratch) / ".nashi/sessions" / session
            pid = int((latest / "pid").read_text())
            try:
                time.sleep(2)
                loading, pressed = "100,30", "100,90"
                # Each field keeps the keyboard while the effects around it come and go.
                for field, first in (("100,150", "a"), ("100,210", "x")):
                    command("tap", field)
                    command("type", first)
                    for button, text in ((loading, "b"), (loading, "c"), (pressed, "d"), (pressed, "e")):
                        command("tap", button)
                        command("type", text)
                events = [line for line in (latest / "output.log").read_text().splitlines() if line.startswith("effect ")]
                self.assertEqual(events, ["effect name " + "abcde"[:n] for n in range(1, 6)]
                                 + ["effect secret " + "xbcde"[:n] for n in range(1, 6)])
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_cover_closes_and_updates_and_a_child_context_traps(self):
        with tempfile.TemporaryDirectory(prefix="nashi-elevated-cover-") as scratch:
            executable = Path(scratch) / "elevated-cover"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "ElevatedLevelCover.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            for style in ("current", "over"):
                with self.subTest(style):
                    trapped = subprocess.run([executable, style], capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertLess(trapped.returncode, 0, trapped.stderr)
                    self.assertIn("unimplemented API reached: UIViewController.present(_:animated:completion:) "
                                  "(declared at", trapped.stderr)

    def test_presented_content_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-elevated-picture-") as scratch:
            executable = Path(scratch) / "elevated-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "ElevatedLevelPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            fonts = dict(os.environ,
                         NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                         NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(screen, *args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch,
                                        env=dict(fonts, NASHI_TEST_SCREEN=screen),
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def close(color, expected):
                return all(abs(a - b) <= 2 for a, b in zip(color, expected))

            command("sheet", "install", "elevated-picture", executable)
            # The screen, whether it has a title, the presented view's top and the box's, and in the light and
            # the dark style the background, the box and what shows just above the presented view.
            cases = (
                ("controller", False, 62, 162, ((255, 255, 255), (242, 242, 247), (204, 204, 204)),
                 ((28, 28, 30), (44, 44, 46), (0, 0, 0))),
                ("sheet", True, 62, 411, ((255, 255, 255), (242, 242, 247), (204, 204, 204)),
                 ((28, 28, 30), (44, 44, 46), (0, 0, 0))),
                ("stack", True, 72, 416, ((255, 255, 255), (242, 242, 247), (224, 224, 224)),
                 ((28, 28, 30), (44, 44, 46), (20, 20, 21))),
                ("cover", True, 0, 411, ((255, 255, 255), (242, 242, 247), None),
                 ((0, 0, 0), (28, 28, 30), None)))
            for screen, titled, top, box_top, light, dark in cases:
                for style, (background, box, above), ink in (("light", light, (0, 0, 0)),
                                                             ("dark", dark, (255, 255, 255))):
                    with self.subTest(screen=screen, style=style):
                        session = command(screen, "run", "elevated-picture", "--appearance", style).strip()
                        pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
                        try:
                            time.sleep(2)
                            image = Path(scratch) / f"{screen}-{style}.png"
                            command(screen, "screenshot", "-o", str(image))
                        finally:
                            os.kill(pid, signal.SIGKILL)
                        pixel = png_pixels(image.read_bytes())

                        def check(x, y, expected, part):
                            self.assertTrue(close(pixel(x * 3, y * 3), expected), (part, pixel(x * 3, y * 3)))

                        # The box is 200 by 60 points.
                        for x, y in ((103, box_top + 1), (299, box_top + 58)):
                            check(x, y, box, "box")
                        check(201, box_top - 3, background, "above the box")
                        check(98, box_top + 30, background, "beside the box")
                        check(20, 700, background, "background")
                        check(120, top + 20, background, "top of the presented view")
                        if above:
                            check(201, top - 3, above, "above the presented view")
                        if titled:
                            inked = sum(close(pixel(column, row), ink)
                                        for row in range((box_top + 60) * 3, (box_top + 82) * 3)
                                        for column in range(101 * 3, 301 * 3))
                            self.assertGreater(inked, 8, "title")

    def test_swiftui_shape_drawing(self):
        with tempfile.TemporaryDirectory(prefix="nashi-shape-drawing-") as scratch:
            executable = Path(scratch) / "shape-drawing"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIShapeDrawing.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            fonts = dict(os.environ,
                         NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                         NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            for section in ("fills", "strokes", "composition", "wide-curves", "buttons", "styles", "semantic",
                            "updates", "mirroring", "tints", "unbounded-outlines",
                            "pixel-corners", "tinted-text"):
                with self.subTest(section):
                    run = subprocess.run([executable, section], env=fonts, capture_output=True, text=True,
                                         timeout=HANG_LIMIT)
                    self.assertEqual(run.returncode, 0, run.stderr)
            for given, diagnostic in (
                    ("negative-width", "Shape.stroke(_:style:)"),
                    ("nan-width", "Shape.stroke(_:style:)"),
                    ("infinite-width", "Shape.stroke(_:style:)"),
                    ("nan-limit", "Shape.stroke(_:style:)"),
                    ("nan-path", "Shape.fill(_:style:)"),
                    ("other-style", "Shape.fill(_:style:)"),
                    ("styled-link", "View.buttonStyle(_:)"),
                    ("destructive-bar-title", "ButtonRole.destructive")):
                with self.subTest(given):
                    run = subprocess.run([executable, given], env=fonts, capture_output=True, text=True,
                                         timeout=HANG_LIMIT)
                    self.assertNotEqual(run.returncode, 0)
                    self.assertIn(f'unimplemented API reached: {diagnostic} (', run.stderr)

    def test_swiftui_symbol_bitmaps_are_bounded_and_kept_for_a_screen_shown_again(self):
        with tempfile.TemporaryDirectory(prefix="nashi-symbol-memory-") as scratch:
            executable = Path(scratch) / "symbol-memory"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUISymbolMemory.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            fonts = dict(os.environ,
                         NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                         NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            for section in ("again", "bounded"):
                with self.subTest(section):
                    run = subprocess.run([executable, section], env=fonts, capture_output=True, text=True,
                                         timeout=HANG_LIMIT)
                    self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_symbol_template_traps_when_resampled(self):
        with tempfile.TemporaryDirectory(prefix="nashi-symbol-template-") as scratch:
            executable = Path(scratch) / "symbol-template"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUISymbolTemplate.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable, "template"], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            symbol = "Image(uiImage:) template rendering"
            for case, member in (("automatic", symbol), ("original", symbol), ("nil", symbol),
                                 ("always-template-original", symbol), ("gradient", "View.foregroundStyle(_:)")):
                with self.subTest(case):
                    trapped = subprocess.run([executable, case], capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertLess(trapped.returncode, 0)
                    self.assertIn(f"unimplemented API reached: {member} (declared at", trapped.stderr)

    def test_swiftui_continuous_stroke_cost(self):
        with tempfile.TemporaryDirectory(prefix="nashi-stroke-cost-") as scratch:
            executable = Path(scratch) / "stroke-cost"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIStrokeCost.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            self.check_swiftui_stroke_program(executable)

    def check_swiftui_stroke_program(self, executable):
        cases = {(shape, width, height, line)
                 for shape in ("RoundedRectangle", "Capsule")
                 for width, height in ((80, 80), (360, 200))
                 for line in (1, 4, 24)}
        ratios = {case: [] for case in cases}
        # A fresh process measures the circular raster before the coverage cache is warm.
        # Take the median of the paired ratios so that contention in one paint cannot decide a case.
        for _ in range(5):
            sample = subprocess.run([executable, "--measure-cold"], capture_output=True, text=True,
                                    timeout=HANG_LIMIT)
            self.assertEqual(sample.returncode, 0, sample.stderr)
            seen = set()
            for row in sample.stdout.splitlines():
                fields = row.split()
                self.assertEqual(len(fields), 9, row)
                shape, width, height, line_width, circular, color, outline, _, _ = fields
                case = (shape, float(width), float(height), float(line_width))
                self.assertIn(case, cases)
                self.assertNotIn(case, seen)
                seen.add(case)
                circular, color, outline = map(float, (circular, color, outline))
                self.assertTrue(all(math.isfinite(cost) and cost > 0 for cost in (circular, color, outline)), row)
                ratios[case].append((color / circular, outline / circular))
            self.assertEqual(seen, cases)
        # See docs/harness/stroke-cost.md for the pre-FrameCost budget.
        for case, paired in sorted(ratios.items()):
            for form, costs in zip(("stroke(_:style:)", "stroke(style:)"), zip(*paired)):
                with self.subTest(case=case, form=form):
                    self.assertLessEqual(statistics.median(costs), 1.4, f"continuous / circular samples: {costs}")
        # Every picture is painted 15 times, so a full machine takes minutes without hanging.
        run = subprocess.run([executable], capture_output=True, text=True, timeout=4 * HANG_LIMIT)
        self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_image_follows_the_content_scheme(self):
        with tempfile.TemporaryDirectory(prefix="nashi-image-scheme-") as scratch:
            executable = Path(scratch) / "image-scheme"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIImageScheme.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            # A catalog image set with a light and a dark file, in a bundle of its own.
            catalog, bundle = Path(scratch) / "Assets.xcassets", Path(scratch) / "Pair.bundle"
            swatch = catalog / "Swatch.imageset"
            swatch.mkdir(parents=True)
            bundle.mkdir()
            metadata = {"author": "xcode", "version": 1}
            (catalog / "Contents.json").write_text(json.dumps({"info": metadata}))
            (swatch / "Contents.json").write_text(json.dumps({"info": metadata, "images": [
                {"idiom": "universal", "scale": "3x", "filename": "any.png"},
                {"idiom": "universal", "scale": "3x", "filename": "dark.png",
                 "appearances": [{"appearance": "luminosity", "value": "dark"}]}]}))
            (swatch / "any.png").write_bytes(solid_png(180, 180, (255, 0, 0)))
            (swatch / "dark.png").write_bytes(solid_png(180, 180, (0, 0, 255)))
            runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]([catalog], bundle, {})
            run = subprocess.run([executable, bundle], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_list_header_text(self):
        with tempfile.TemporaryDirectory(prefix="nashi-list-header-text-") as scratch:
            executable = Path(scratch) / "list-header-text"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIListHeaderText.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            for case in ("system-design", "font-weight", "custom-weight"):
                checked = subprocess.run([executable, case], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(checked.returncode, 0, f"{case}: {checked.stderr}")
            for case, member in (("system-size", "Font.system(size:weight:design:)"),
                                 ("label-segment", "Picker segment other than Text")):
                trapped = subprocess.run([executable, case], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertLess(trapped.returncode, 0, case)
                self.assertIn(f"unimplemented API reached: {member} (declared at", trapped.stderr, case)

    def test_swiftui_modifier_on_a_lazy_stacks_collection_applies_to_each_row(self):
        with tempfile.TemporaryDirectory(prefix="nashi-lazy-rows-") as scratch:
            executable = Path(scratch) / "lazy-rows"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUILazyRows.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_a_layout_that_does_not_rest_ends_the_program_with_its_view(self):
        with tempfile.TemporaryDirectory(prefix="nashi-scroll-rounds-") as scratch:
            executable = Path(scratch) / "scroll-rounds"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", "-O", *flags["swiftc_flags"], str(HERE / "SwiftUIScrollRounds.swift"),
                 str(REPOSITORY / "Sources/SwiftUI/LayoutRounds.swift"), *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertLess(run.returncode, 0, run.stdout)
            self.assertEqual(run.stdout, "at rest\n", run.stderr)
            self.assertIn("SwiftUI: the layout does not come to rest: ScrollView<Probe> asked for another pass "
                          "16 times in a row, the last time because its content size changed", run.stderr)

    def test_swiftui_list_styling_refusals(self):
        with tempfile.TemporaryDirectory(prefix="nashi-list-styling-") as scratch:
            executable = Path(scratch) / "list-styling"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIListStyling.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable, "offsets"], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            for case, message in (
                    ("move-offset", "move(fromOffsets:toOffset:) with an offset out of range"),
                    ("move-destination", "move(fromOffsets:toOffset:) with an offset out of range"),
                    ("remove-offset", "remove(atOffsets:) with an offset out of range"),
                    ("inset-nan", "View.listRowInsets(_:_:) with a non-finite length"),
                    ("insets-infinite", "View.listRowInsets(_:) with a non-finite length"),
                    ("margin-infinite", "View.contentMargins(_:_:for:) with a non-finite length"),
                    ("scroll-margins", "unimplemented API reached: ScrollView.contentMargins (declared at"),
                    ("row-scroll-margins", "unimplemented API reached: ScrollView.contentMargins (declared at")):
                with self.subTest(case):
                    trapped = subprocess.run([executable, case], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertLess(trapped.returncode, 0, trapped.stderr)
                    self.assertIn(message, trapped.stderr)

    def test_swiftui_observed_closures(self):
        with tempfile.TemporaryDirectory(prefix="nashi-observed-closures-") as scratch:
            executable = Path(scratch) / "observed-closures"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIObservedClosures.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_scrolled_bar(self):
        with tempfile.TemporaryDirectory(prefix="nashi-scrolled-bar-") as scratch:
            executable = Path(scratch) / "scrolled-bar"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIScrolledBar.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_timeline_views(self):
        with tempfile.TemporaryDirectory(prefix="nashi-timeline-views-") as scratch:
            executable = Path(scratch) / "timeline-views"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUITimelineViews.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def run(*mode):
                # One wait of the program may last HANG_LIMIT and then names what did not advance.
                return subprocess.run([executable, str(HANG_LIMIT), *mode], env=environment, capture_output=True,
                                      text=True, timeout=2 * HANG_LIMIT)

            passed = run()
            self.assertEqual(passed.returncode, 0, passed.stderr)
            views = "bare, stacked, custom, button, around"
            for mode, diagnostic in (
                    ("hidden-goes-on", "A row out of sight reads no more entries: went on: " + views),
                    ("return-stays-still", "A row back in sight advances again: did not advance: " + views)):
                with self.subTest(mode):
                    broken = run(mode)
                    self.assertLess(broken.returncode, 0, broken.stderr)
                    self.assertIn(diagnostic, broken.stderr)

    def test_swiftui_overlay_control_frames(self):
        with tempfile.TemporaryDirectory(prefix="nashi-overlay-control-frames-") as scratch:
            executable = Path(scratch) / "overlay-control-frames"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIOverlayControlFrames.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_pushed_screens(self):
        with tempfile.TemporaryDirectory(prefix="nashi-pushed-screens-") as scratch:
            executable = Path(scratch) / "pushed-screens"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIPushedScreens.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_accessibility_environment(self):
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-environment-") as scratch:
            executable = Path(scratch) / "accessibility-environment"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIAccessibilityEnvironment.swift"), str(HERE / "DeferredWork.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)

    def test_swiftui_accessibility_client_under_search_field(self):
        with tempfile.TemporaryDirectory(prefix="nashi-client-field-") as scratch:
            executable = Path(scratch) / "client-field"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIAccessibilityClientField.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            # The only image view narrower than 30 points on this screen is the search field's.
            def magnifiers(node):
                own = [node["frame"][2]] if node["class"] == "UIImageView" and node["frame"][2] < 30 else []
                return own + [width for child in node["children"] for width in magnifiers(child)]

            command("install", "client-field", executable)
            session = command("run", "client-field").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                # The search field comes with the list that replaces the progress view.
                def loaded(tree):
                    found = magnifiers(tree)
                    self.assertEqual(len(found), 1, found)
                    self.assertAlmostEqual(found[0], 62 / 3, delta=1e-4)

                settled_screen(command, loaded)
                widths = [magnifiers(json.loads(command("tree"))) for _ in range(3)]
                for found, width in zip(widths, (62 / 3, 62 / 3, 61 / 3)):
                    self.assertEqual(len(found), 1, widths)
                    self.assertAlmostEqual(found[0], width, delta=1e-4, msg=widths)
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_session_client_arrives_only_when_asked_of_an_unobserved_reading(self):
        with tempfile.TemporaryDirectory(prefix="nashi-client-request-") as scratch:
            executable = Path(scratch) / "client-field"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIAccessibilityClientField.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result.stdout

            def magnifiers(node):
                own = [node["frame"][2]] if node["class"] == "UIImageView" and node["frame"][2] < 30 else []
                return own + [width for child in node["children"] for width in magnifiers(child)]

            command("install", "client-field", executable)
            session = command("run", "client-field").strip()
            pid = int((Path(scratch) / ".nashi/sessions" / session / "pid").read_text())
            try:
                # The search field comes with the list that replaces the progress view.
                def loaded(tree):
                    found = magnifiers(tree)
                    self.assertEqual(len(found), 1, found)
                    self.assertAlmostEqual(found[0], 62 / 3, delta=1e-4)

                settled_screen(command, loaded)
                command("tree", "--no-client", "--bring-client", status=2)
                flags = ["--no-client"] * 3 + ["--bring-client", "--no-client"]
                widths = [magnifiers(json.loads(command("tree", flag))) for flag in flags]
                # The reading the client comes with shows the screen before it.
                for found, width in zip(widths, [62 / 3] * 4 + [61 / 3]):
                    self.assertEqual(len(found), 1, widths)
                    self.assertAlmostEqual(found[0], width, delta=1e-4, msg=widths)
            finally:
                os.kill(pid, signal.SIGKILL)

    def test_swiftui_accessibility_client(self):
        with tempfile.TemporaryDirectory(prefix="nashi-accessibility-client-") as scratch:
            executable = Path(scratch) / "accessibility-client"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIAccessibilityClient.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "accessibility-client", executable)
            latest = Path(scratch) / ".nashi/sessions/latest"
            path = latest / "output.log"

            def readings():
                if not path.exists():
                    return []
                return [line for line in path.read_text().splitlines() if line.startswith("reading ")]

            # The app ends itself once the sheet has appeared, so `--wait` returns with its status.
            runner = subprocess.Popen([REPOSITORY / "nashi", "run", "accessibility-client", "--wait"], cwd=scratch,
                                      env=environment, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            try:
                deadline = time.monotonic() + HANG_LIMIT
                while len(readings()) < 2 and runner.poll() is None and time.monotonic() < deadline:
                    time.sleep(0.05)
                self.assertIsNone(runner.poll(), readings())
                # One read of the screen is no client: it arrives with a read that finds the screen unchanged.
                command("tree")
                self.assertEqual(sorted(readings()), ["reading root appear false", "reading written appear false"],
                                 path.read_text())
                command("tree")
                _, errors = runner.communicate(timeout=HANG_LIMIT)
                log = path.read_text()
                self.assertEqual(runner.returncode, 0, errors + log)
            finally:
                # The app is the runner's child in a session of its own: ending the runner does not end it.
                if runner.poll() is None:
                    if latest.exists():
                        os.kill(int((latest / "pid").read_text()), signal.SIGKILL)
                    runner.kill()
                    runner.communicate()
            lines = readings()
            # The mount's two readers appear in either order; the unwritten views after them are in sequence.
            self.assertEqual(sorted(lines[:2]), ["reading root appear false", "reading written appear false"], log)
            self.assertEqual([line for line in lines[2:] if " written " not in line],
                             ["reading root change true", "reading pushed appear true", "reading sheet appear true"], log)
            # The client's value wins over the write; the sheet's presentation reads the write once more.
            self.assertEqual([line for line in lines[2:] if " written " in line],
                             ["reading written change true", "reading written change false"], log)

    def run_read_until_exit(self, name, scratch, environment):
        # The accessibility client arrives only while the session is read; the app ends itself.
        latest = Path(scratch) / ".nashi/sessions/latest"
        runner = subprocess.Popen([REPOSITORY / "nashi", "run", name, "--wait"], cwd=scratch, env=environment,
                                  stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        try:
            deadline = time.monotonic() + HANG_LIMIT
            while runner.poll() is None and time.monotonic() < deadline:
                # A read fails before the app serves it and once it has ended; its exit status is what counts.
                subprocess.run([REPOSITORY / "nashi", "tree"], cwd=scratch, env=environment,
                               capture_output=True, timeout=HANG_LIMIT)
                time.sleep(0.5)
            _, errors = runner.communicate(timeout=1)
            log = (latest / "output.log").read_text()
            self.assertEqual(runner.returncode, 0, errors + log)
            return log
        finally:
            # The app is the runner's child in a session of its own: ending the runner does not end it.
            if runner.poll() is None:
                if latest.exists():
                    os.kill(int((latest / "pid").read_text()), signal.SIGKILL)
                runner.kill()
                runner.communicate()

    def test_swiftui_written_accessibility(self):
        with tempfile.TemporaryDirectory(prefix="nashi-written-accessibility-") as scratch:
            executable = Path(scratch) / "written-accessibility"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIWrittenAccessibility.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "written-accessibility", executable)
            log = self.run_read_until_exit("written-accessibility", scratch, environment)
            lines = [line for line in log.splitlines() if line.startswith("reading ")]
            def readings(name):
                prefix = f"reading {name} "
                return [line.removeprefix(prefix) for line in lines if line.startswith(prefix)]

            # Installed content reads the write once; the client's value then wins over it.
            # A presentation and a dismissal of a sheet install the presenter's content again.
            self.assertEqual(readings("root"), ["appear false", "change true", "appear true",
                                                "change false", "change true", "change false", "change true"], log)
            self.assertEqual(readings("pushed"), ["appear false", "change true"], log)
            self.assertEqual(readings("sheet"), ["appear false", "change true"], log)
            self.assertEqual(readings("stacked"), ["appear false", "change true"], log)
            self.assertEqual(readings("copy"), ["Optional(false)"], log)

    def test_swiftui_screen_sheet_accessibility(self):
        with tempfile.TemporaryDirectory(prefix="nashi-screen-sheet-accessibility-") as scratch:
            executable = Path(scratch) / "screen-sheet-accessibility"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUIScreenSheetAccessibility.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "screen-sheet-accessibility", executable)
            log = self.run_read_until_exit("screen-sheet-accessibility", scratch, environment)

            def readings(name):
                prefix = f"reading {name} "
                return [line.removeprefix(prefix) for line in log.splitlines() if line.startswith(prefix)]

            # A sheet from inside a screen takes the client's value, though a write in its content
            # is read at installation. Only the root screen reads the presenter's write again.
            self.assertEqual(readings("from-root"), ["appear true"], log)
            self.assertEqual(readings("from-pushed"), ["appear true"], log)
            self.assertEqual(readings("inner"), ["appear false", "change true"], log)
            self.assertEqual(readings("pushed"), ["appear false", "change true"], log)
            self.assertEqual(readings("root"), ["appear false", "change true"]
                             + ["change false", "change true"] * 3, log)

    def test_swiftui_launch_order(self):
        with tempfile.TemporaryDirectory(prefix="nashi-launch-order-") as scratch:
            executable = Path(scratch) / "launch-order"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"],
                 str(HERE / "SwiftUILaunchOrder.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], env=environment, capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
            self.assertEqual(run.stdout.splitlines(), ["launch order checked"])

    def test_swiftui_shape_body_references(self):
        with tempfile.TemporaryDirectory(prefix="nashi-shape-body-") as scratch:
            source = Path(scratch) / "ShapeBody.swift"
            source.write_text('''// SPDX-License-Identifier: Apache-2.0
import SwiftUI

struct CustomShape: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor func references() {
    let path: @MainActor (Path) -> Path.Body = { $0.body }
    let rectangle: @MainActor (Rectangle) -> Rectangle.Body = { $0.body }
    let rounded: @MainActor (RoundedRectangle) -> RoundedRectangle.Body = { $0.body }
    let custom: @MainActor (CustomShape) -> CustomShape.Body = { $0.body }
    _ = (path, rectangle, rounded, custom)
}

@main struct ShapeBody {
    static func main() { references() }
}
''')
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(source),
                 *flags["link_flags"], "-o", str(Path(scratch) / "shape-body")],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)

    def test_swiftui_text_line_alignment(self):
        with tempfile.TemporaryDirectory(prefix="nashi-text-line-alignment-") as scratch:
            scratch = Path(scratch)
            source = scratch / "TextLineAlignment.swift"
            executable = scratch / "text-line-alignment"
            source.write_text('''// SPDX-License-Identifier: Apache-2.0
import CoreGraphics

@main struct TextLineAlignment {
    static func main() {
        let widths: [(full: CGFloat, visible: CGFloat)] = [(40, 30), (50, 50)]
        func frames(_ alignment: TextAlignment, _ direction: LayoutDirection) -> [CGRect] {
            Text.alignedLineFrames(widths, lineHeight: 20, alignment: alignment, direction: direction)
        }
        let leading = [CGRect(x: 0, y: 0, width: 40, height: 20), CGRect(x: 0, y: 20, width: 50, height: 20)]
        let centered = [CGRect(x: 10, y: 0, width: 40, height: 20), CGRect(x: 0, y: 20, width: 50, height: 20)]
        let trailing = [CGRect(x: 20, y: 0, width: 40, height: 20), CGRect(x: 0, y: 20, width: 50, height: 20)]
        precondition(frames(.leading, .leftToRight) == leading)
        precondition(frames(.center, .leftToRight) == centered)
        precondition(frames(.trailing, .leftToRight) == trailing)
        precondition(frames(.leading, .rightToLeft) == trailing)
        precondition(frames(.trailing, .rightToLeft) == leading)
        precondition(frames(.center, .rightToLeft) == centered)
    }
}
''')
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            module_sources = REPOSITORY / "Sources/SwiftUI"
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-module-name", "SwiftUI", "-package-name", "NashiUI", "-parse-as-library", *flags["swiftc_flags"],
                 *(str(path) for path in sorted(module_sources.glob("*.swift")) if path.is_file()),
                 str(source), *flags["link_flags"],
                 "-o", str(executable)], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertEqual(run.stdout, "")

    def test_named_color_app_runs_from_its_xcode_project_directory(self):
        with tempfile.TemporaryDirectory(prefix="nashi-named-color-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(REPOSITORY / "Tests/NamedColorApp/src", source,
                            ignore=shutil.ignore_patterns(".build"))
            self.assertFalse((source / "Package.swift").exists())

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=scratch,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("build", source)
            session = json.loads(command("run", source, "--json"))["session"]
            running = Path(scratch) / ".nashi/sessions" / session
            pid = int((running / "pid").read_text())
            try:
                deadline = time.monotonic() + HANG_LIMIT
                log = ""
                while "NASHI_LAUNCH_ACTIVE\n" not in log:
                    self.assertLess(time.monotonic(), deadline, log)
                    time.sleep(0.05)
                    log = (running / "output.log").read_text()
            finally:
                os.kill(pid, signal.SIGKILL)
            recording = json.loads((REPOSITORY / "Tests/NamedColorApp/recorded-launch.json").read_bytes())
            self.assertEqual([line for line in log.splitlines() if line.startswith("NASHI_LAUNCH: ")],
                             ["NASHI_LAUNCH: " + line for line in recording["lines"]])

    def test_animated_present_then_dismiss_logs_the_recorded_order(self):
        with tempfile.TemporaryDirectory(prefix="nashi-present-dismiss-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(REPOSITORY / "Tests/PresentThenDismissApp/src", source,
                            ignore=shutil.ignore_patterns(".build"))
            result = subprocess.run(
                [REPOSITORY / "tools/app-launch-log", source,
                 REPOSITORY / "Tests/PresentThenDismissApp/recorded-launch.json",
                 "--target-log", Path(scratch) / "target.log"],
                capture_output=True, text=True, timeout=400)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_app_fonts_app_logs_what_the_oracle_recorded(self):
        fonts = REPOSITORY / "conformance/fonts"
        environment = dict(os.environ,
                           NASHI_SYSTEM_FONT_REGULAR=str(fonts / "BIZUDGothic-Regular.ttf"),
                           NASHI_SYSTEM_FONT_BOLD=str(fonts / "BIZUDGothic-Bold.ttf"))
        with tempfile.TemporaryDirectory(prefix="nashi-app-fonts-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(REPOSITORY / "Tests/AppFontsApp/src", source,
                            ignore=shutil.ignore_patterns(".build"))

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            bundle = Path(json.loads(command("build", source, "--json"))["bundle"])
            # The app's own three faces, and those every build stages for the system font and for fonts asked by name.
            self.assertEqual(sorted(path.relative_to(bundle).as_posix() for path in bundle.rglob("*.ttf")),
                             [".nashi-fallback-fonts/BIZUDGothic-Bold.ttf",
                              ".nashi-fallback-fonts/BIZUDGothic-Regular.ttf",
                              ".nashi-named-fonts/MPLUSRounded1c-Regular.ttf",
                              ".nashi-system-fonts/LiberationMono-Bold.ttf",
                              ".nashi-system-fonts/LiberationMono-BoldItalic.ttf",
                              ".nashi-system-fonts/LiberationMono-Italic.ttf",
                              ".nashi-system-fonts/LiberationMono-Regular.ttf",
                              ".nashi-system-fonts/LiberationSans-Bold.ttf",
                              ".nashi-system-fonts/LiberationSans-BoldItalic.ttf",
                              ".nashi-system-fonts/LiberationSans-Italic.ttf",
                              ".nashi-system-fonts/LiberationSans-Regular.ttf",
                              "Fonts/BIZUDGothic-Regular.ttf", "Fonts/LiberationSans-Bold.ttf",
                              "LiberationSans-Regular.ttf"])
            session = json.loads(command("run", source, "--json"))["session"]
            running = Path(scratch) / ".nashi/sessions" / session
            pid = int((running / "pid").read_text())
            try:
                deadline = time.monotonic() + HANG_LIMIT
                log = ""
                while "NASHI_LAUNCH_ACTIVE\n" not in log:
                    self.assertLess(time.monotonic(), deadline, log)
                    time.sleep(0.05)
                    log = (running / "output.log").read_text()
            finally:
                os.kill(pid, signal.SIGKILL)
            recording = json.loads((REPOSITORY / "Tests/AppFontsApp/recorded-launch.json").read_bytes())
            self.assertEqual([line for line in log.splitlines() if line.startswith("NASHI_LAUNCH: ")],
                             ["NASHI_LAUNCH: " + line for line in recording["lines"]])

    def test_resource_compiler_copies_plain_files_to_their_places(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        with tempfile.TemporaryDirectory(prefix="nashi-plain-files-") as scratch:
            root = Path(scratch)
            names = ("Deep/Down/records.json", "Note.txt", "marker", "photo.jpg", "en.lproj/Words.txt",
                     "ja.lproj/Words.txt")
            for name in names:
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_bytes(name.encode())
            bundle = root / "App.app"
            bundle.mkdir()
            compile_resources([root / name for name in names], bundle, {})
            self.assertEqual({path.relative_to(bundle).as_posix(): path.read_bytes().decode()
                              for path in bundle.rglob("*") if path.is_file()},
                             {"records.json": names[0], "Note.txt": names[1], "marker": names[2],
                              "photo.jpg": names[3], "en.lproj/Words.txt": names[4],
                              "ja.lproj/Words.txt": names[5]})
            (root / "NashiImages").write_bytes(b"x")
            with self.assertRaisesRegex(ValueError, "another resource has the bundle path"):
                compile_resources([root / "NashiImages"], bundle, {})
            with self.assertRaisesRegex(ValueError, "another resource has the bundle path"):
                compile_resources([root / "en.lproj/Words.txt"], bundle, {})

    def test_resource_compiler_places_the_files_of_a_language_directory(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        png = b"\x89PNG\r\n\x1a\n"
        with tempfile.TemporaryDirectory(prefix="nashi-language-files-") as scratch:
            root = Path(scratch)
            (root / "en.lproj").mkdir()
            (root / "ja.lproj").mkdir()
            (root / "en.lproj/Words.txt").write_bytes(b"en")
            (root / "en.lproj/.hidden").write_bytes(b"x")
            (root / "ja.lproj/picture.png").write_bytes(png)
            bundle = root / "App.app"
            bundle.mkdir()
            compile_resources([root / "en.lproj", root / "ja.lproj/picture.png"], bundle, {})
            self.assertEqual({path.relative_to(bundle).as_posix(): path.read_bytes()
                              for path in bundle.rglob("*") if path.is_file()},
                             {"en.lproj/Words.txt": b"en", "ja.lproj/picture.png": png})
            for name, reason in (("Main.storyboard", "unsupported resource kind .storyboard"),
                                 ("Words.strings", "unsupported resource kind .strings"),
                                 ("Sub", "directory in a language's directory")):
                directory = root / name / "de.lproj"
                directory.mkdir(parents=True)
                if name == "Sub":
                    (directory / name).mkdir()
                else:
                    (directory / name).write_bytes(b"x")
                with self.subTest(name=name), self.assertRaisesRegex(ValueError, reason):
                    compile_resources([directory], bundle, {})
            (root / "EN.lproj").mkdir()
            (root / "EN.lproj/Other.txt").write_bytes(b"x")
            with self.assertRaisesRegex(ValueError, "another resource has the bundle path"):
                compile_resources([root / "EN.lproj"], bundle, {})

    def test_resource_compiler_compiles_image_sets_without_scales(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        png = b"\x89PNG\r\n\x1a\n"
        metadata = {"info": {"author": "xcode", "version": 1}}
        any_image = {"idiom": "universal", "filename": "a.png"}
        dark = {**any_image, "appearances": [{"appearance": "luminosity", "value": "dark"}]}
        cases = (([any_image, dark], None), ([any_image, {**dark, "scale": "2x"}], None),
                 ([any_image, {**any_image, "scale": "2x"}], "duplicate image variant"),
                 ([{**any_image, "scale": "1x"}, any_image], "duplicate image variant"),
                 ([any_image, any_image], "duplicate image variant"),
                 ([{**any_image, "scale": None}], "unsupported image variant"))
        for images, reason in cases:
            with self.subTest(images=images), tempfile.TemporaryDirectory(prefix="nashi-unscaled-") as scratch:
                root = Path(scratch)
                directory = root / "Assets.xcassets/Name.imageset"
                directory.mkdir(parents=True)
                (root / "Assets.xcassets/Contents.json").write_text(json.dumps(metadata))
                (directory / "Contents.json").write_text(json.dumps({**metadata, "images": images}))
                (directory / "a.png").write_bytes(png)
                bundle = root / "App.app"
                bundle.mkdir()
                if reason:
                    with self.assertRaisesRegex(ValueError, reason):
                        compile_resources([root / "Assets.xcassets"], bundle, {})
                    continue
                compile_resources([root / "Assets.xcassets"], bundle, {})
                record = plistlib.loads((bundle / "NashiImages/Name.plist").read_bytes())
                self.assertEqual([(one["scale"], one["appearance"]) for one in record["images"]],
                                 [(1, "any"), (int(images[1].get("scale", "1x")[0]), "dark")])

    def test_described_app_reads_its_bundled_files(self):
        def chunk(kind, data):
            return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

        png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 5, 7, 8, 2, 0, 0, 0))
               + chunk(b"IDAT", zlib.compress((b"\0" + b"\x10\x80\xf0" * 5) * 7)) + chunk(b"IEND", b""))
        metadata = {"info": {"author": "xcode", "version": 1}}
        files = {
            "project.yml": """name: Pantry
targets:
  Pantry:
    type: application
    platform: iOS
    sources:
      - path: Sources
      - path: Assets.xcassets
      - path: Data/shelf.json
      - path: Jars
        type: folder
      - path: Cellar
        type: folder
        optional: true
    info:
      path: Info.plist
      properties:
        UILaunchScreen: {}
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: org.nashi.Pantry
""",
            "Data/shelf.json": "[1]",
            "Sources/en.lproj/note.txt": "fig",
            "Jars/Top/label.txt": "plum",
            "Assets.xcassets/Contents.json": json.dumps(metadata),
            "Assets.xcassets/Apple.imageset/Contents.json": json.dumps(
                {**metadata, "images": [{"idiom": "universal", "filename": "a.png"}]}),
            "Sources/main.swift": """import UIKit

final class Delegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let shelf = Bundle.main.url(forResource: "shelf", withExtension: "json")
        let label = Bundle.main.url(forResource: "label", withExtension: "txt", subdirectory: "Jars/Top")
        let note = Bundle.main.url(forResource: "note", withExtension: "txt")
        let image = UIImage(named: "Apple")
        for name in ["pear", "pear.png", "Jars/Top/quince", "plum"] {
            print("loose \\(name) \\(UIImage(named: name).map { "\\($0.size.width) \\($0.scale)" } ?? "nil")")
        }
        print("note \\(note.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "nil")")
        print("shelf \\(shelf.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "nil")")
        print("label \\(label.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "nil")")
        print("image \\(image.map { "\\($0.size.width) \\($0.size.height) \\($0.scale)" } ?? "nil")")
        print("DONE")
        fflush(nil)
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
""",
        }
        with tempfile.TemporaryDirectory(prefix="nashi-pantry-") as scratch:
            source = Path(scratch) / "src"
            for name, value in files.items():
                (source / name).parent.mkdir(parents=True, exist_ok=True)
                (source / name).write_text(value)
            (source / "Assets.xcassets/Apple.imageset/a.png").write_bytes(png)
            (source / "Sources/en.lproj/pear@2x.png").write_bytes(png)
            (source / "Jars/Top/quince.png").write_bytes(png)

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=scratch,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            session = json.loads(command("run", source, "--json"))["session"]
            running = Path(scratch) / ".nashi/sessions" / session
            pid = int((running / "pid").read_text())
            try:
                deadline = time.monotonic() + HANG_LIMIT
                log = ""
                while "DONE\n" not in log:
                    self.assertLess(time.monotonic(), deadline, log)
                    time.sleep(0.05)
                    log = (running / "output.log").read_text()
            finally:
                os.kill(pid, signal.SIGKILL)
            self.assertEqual([line for line in log.splitlines() if line.startswith(("loose ", "shelf ", "label ", "note ", "image "))],
                             ["loose pear 2.5 2.0", "loose pear.png 2.5 2.0", "loose Jars/Top/quince 5.0 1.0",
                              "loose plum nil", "note fig", "shelf [1]", "label plum", "image 5.0 7.0 1.0"])

    def test_resource_compiler_copies_fonts_and_folders(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        with tempfile.TemporaryDirectory(prefix="nashi-font-resources-") as scratch:
            root = Path(scratch)
            (root / "One").mkdir()
            (root / "Fonts/Inner").mkdir(parents=True)
            (root / "One/Face.OTF").write_bytes(b"face")
            (root / "Fonts/Inner/.hidden").write_bytes(b"hidden")
            bundle = root / "App.app"
            bundle.mkdir()
            compile_resources([root / "One/Face.OTF", root / "Fonts"], bundle, {})
            self.assertEqual((bundle / "Face.OTF").read_bytes(), b"face")
            self.assertEqual((bundle / "Fonts/Inner/.hidden").read_bytes(), b"hidden")

    def test_resource_compiler_rejects_font_and_folder_inputs(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        with tempfile.TemporaryDirectory(prefix="nashi-font-resources-") as scratch:
            root = Path(scratch)
            for directory in ("a", "b", "Text.lproj", "Linked", "Piped", "Cased"):
                (root / directory).mkdir()
            for name in ("a/Face.ttf", "b/face.ttf", "a/Info.plist", "a/Main.storyboard",
                         "Cased/Name", "Cased/name"):
                (root / name).write_bytes(b"x")
            (root / "Linked/link").symlink_to(root / "a/Face.ttf")
            os.mkfifo(root / "Piped/pipe.ttf")
            (root / "Link.ttf").symlink_to(root / "a/Face.ttf")
            cases = (
                (["a/Face.ttf", "b/face.ttf"], "another resource has the bundle path"),
                (["a/Info.plist"], "unsupported resource kind"),
                (["a/Main.storyboard"], "unsupported resource kind .storyboard"),
                (["Text.lproj"], "unsupported resource kind"),
                (["Linked"], "must be a regular file"),
                (["Piped"], "must be a regular file"),
                (["Link.ttf"], "must be a regular file"),
                (["Cased"], "differ only in case"),
            )
            for index, (names, message) in enumerate(cases):
                with self.subTest(names=names):
                    bundle = root / f"App{index}.app"
                    bundle.mkdir()
                    with self.assertRaisesRegex(ValueError, message):
                        compile_resources([root / name for name in names], bundle, {})

    def test_resource_compiler_rejects_unsupported_color_variants(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        color = {"color-space": "srgb", "components": {"red": "0", "green": "0", "blue": "0", "alpha": "1"}}
        any_slot = {"idiom": "universal", "color": color}

        def appearance(value, name="luminosity"):
            return {**any_slot, "appearances": [{"appearance": name, "value": value}]}

        cases = (
            [any_slot, appearance("light")], [any_slot, appearance("high", "contrast")],
            [any_slot, any_slot], [any_slot, appearance("dark"), appearance("dark")],
            [appearance("dark")], [{"idiom": "universal"}, appearance("dark")],
            [{**any_slot, "idiom": "iphone"}], [],
        )
        for colors in cases:
            with self.subTest(colors=colors), tempfile.TemporaryDirectory(prefix="nashi-colors-") as scratch:
                root = Path(scratch)
                assets = root / "Assets.xcassets"
                (assets / "Accent.colorset").mkdir(parents=True)
                metadata = {"info": {"author": "xcode", "version": 1}}
                (assets / "Contents.json").write_text(json.dumps(metadata))
                (assets / "Accent.colorset/Contents.json").write_text(json.dumps({**metadata, "colors": colors}))
                with self.assertRaisesRegex(ValueError, "unsupported color variant"):
                    compile_resources([assets], root / "App.app", {})

    def test_resource_compiler_rejects_invalid_inputs(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        with tempfile.TemporaryDirectory(prefix="nashi-resource-validation-") as scratch:
            root = Path(scratch)
            catalog = root / "Localizable.xcstrings"
            bundle = root / "App.app"
            bundle.mkdir()
            for kind in ("missing", "directory", "symlink", "fifo"):
                with self.subTest(kind=kind):
                    if kind == "directory":
                        catalog.mkdir()
                    elif kind == "symlink":
                        catalog.symlink_to(root / "absent")
                    elif kind == "fifo":
                        os.mkfifo(catalog)
                    with self.assertRaises((ValueError, OSError)):
                        compile_resources([catalog], bundle, {})
                    if kind == "directory":
                        catalog.rmdir()
                    elif kind != "missing":
                        catalog.unlink()
            hidden = root / ".Localizable.xcstrings"
            hidden.write_text('{"version":"1.0","sourceLanguage":"en","strings":{}}')
            compile_resources([hidden], bundle, {})
            self.assertTrue((bundle / "en.lproj/.Localizable.strings").is_file())
            wrong_case = root / "Localizable.XCSTRINGS"
            wrong_case.write_text(hidden.read_text())
            with self.assertRaisesRegex(ValueError, "unsupported resource kind .XCSTRINGS"):
                compile_resources([wrong_case], bundle, {})
            catalog.write_text('{"version":"1.0","version":"1.0"}')
            with self.assertRaisesRegex(ValueError, "duplicate JSON key version"):
                compile_resources([catalog], bundle, {})
            catalog.write_text('{"version":"1.0","sourceLanguage":"en","strings":{}}')
            with self.assertRaises(FileExistsError):
                compile_resources([catalog, catalog], bundle, {})

            assets = root / "Assets.xcassets"
            color = assets / "Accent.colorset"
            color.mkdir(parents=True)
            metadata = {"info": {"author": "xcode", "version": 1}}
            (assets / "Contents.json").write_text(json.dumps(metadata))
            components = {"red": "0.25", "green": "0.5", "blue": "0.75", "alpha": "1.0"}
            for invalid in ("NaN", "Infinity", "-Infinity", "-0.1", "1.1", "not a number", True):
                with self.subTest(invalid=invalid):
                    components["red"] = invalid
                    (color / "Contents.json").write_text(json.dumps({**metadata, "colors": [
                        {"idiom": "universal", "color": {"color-space": "srgb", "components": components}}]}))
                    with self.assertRaisesRegex(ValueError, "invalid red component"):
                        compile_resources([assets], bundle, {})
            self.assertFalse((bundle / "NashiColors/Accent.plist").exists())
            components["red"] = "0.25"
            (color / "Contents.json").write_text(json.dumps({**metadata, "colors": [
                {"idiom": "universal", "color": {"color-space": "display-p3", "components": components}}]}))
            with self.assertRaisesRegex(ValueError, "unsupported color space display-p3"):
                compile_resources([assets], bundle, {})

    def test_named_images_match_the_recorded_launch(self):
        self.assert_launch_log_is_recorded(REPOSITORY / "Tests/NamedImagesApp")

    def test_asset_images_match_the_recorded_launch(self):
        self.assert_launch_log_is_recorded(REPOSITORY / "Tests/AssetImagesApp")

    def assert_launch_log_is_recorded(self, app):
        recorded = json.loads((app / "recorded-launch.json").read_bytes())["lines"]
        with tempfile.TemporaryDirectory(prefix="nashi-named-images-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(app / "src", source, ignore=shutil.ignore_patterns(".build"))
            started = subprocess.run([REPOSITORY / "nashi", "run", source, "--json"], cwd=scratch,
                                     capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(started.returncode, 0, started.stdout + started.stderr)
            session = Path(scratch) / ".nashi/sessions" / json.loads(started.stdout)["session"]
            pid = int((session / "pid").read_text())
            try:
                deadline = time.monotonic() + HANG_LIMIT
                while b"NASHI_LAUNCH_ACTIVE\n" not in (log := (session / "output.log").read_bytes()):
                    self.assertLess(time.monotonic(), deadline, log)
                    time.sleep(0.05)
            finally:
                os.kill(pid, signal.SIGKILL)
            prefix = "NASHI_LAUNCH: "
            self.assertEqual([line.removeprefix(prefix) for line in log.decode().splitlines()
                              if line.startswith(prefix)], recorded)

    def test_resource_kinds_match_the_recorded_launch(self):
        app = REPOSITORY / "Tests/ResourceKindsApp"
        recorded = json.loads((app / "recorded-launch.json").read_bytes())["lines"]
        with tempfile.TemporaryDirectory(prefix="nashi-resource-kinds-") as scratch:
            source = Path(scratch) / "src"
            shutil.copytree(app / "src", source, ignore=shutil.ignore_patterns(".build"))
            started = subprocess.run([REPOSITORY / "nashi", "run", source, "--json"], cwd=scratch,
                                     capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(started.returncode, 0, started.stdout + started.stderr)
            session = Path(scratch) / ".nashi/sessions" / json.loads(started.stdout)["session"]
            pid = int((session / "pid").read_text())
            try:
                deadline = time.monotonic() + HANG_LIMIT
                while b"NASHI_LAUNCH_ACTIVE\n" not in (log := (session / "output.log").read_bytes()):
                    self.assertLess(time.monotonic(), deadline, log)
                    time.sleep(0.05)
            finally:
                os.kill(pid, signal.SIGKILL)
            prefix = "NASHI_LAUNCH: "
            self.assertEqual([line.removeprefix(prefix) for line in log.decode().splitlines()
                              if line.startswith(prefix)], recorded)

    def test_resource_compiler_writes_property_lists_in_binary_form(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        with tempfile.TemporaryDirectory(prefix="nashi-property-lists-") as scratch:
            root = Path(scratch)
            value = {"b": [1.5, True, b"\0"], "a": "text"}
            (root / "en.lproj").mkdir()
            names = ("xml.plist", "en.lproj/binary.plist")
            (root / names[0]).write_bytes(plistlib.dumps(value))
            (root / names[1]).write_bytes(plistlib.dumps(value, fmt=plistlib.FMT_BINARY))
            bundle = root / "App.app"
            bundle.mkdir()
            compile_resources([root / name for name in names], bundle, {})
            for name in names:
                data = (bundle / name).read_bytes()
                self.assertEqual(data[:8], b"bplist00")
                self.assertEqual(plistlib.loads(data), value)
            for index, data in enumerate((b"not a list", b"<?xml version='1.0'?><plist><dict>",
                                          b"<plist><integer>99999999999999999999999</integer></plist>")):
                broken = root / f"broken{index}.plist"
                broken.write_bytes(data)
                with self.subTest(data=data), self.assertRaisesRegex(ValueError, broken.name):
                    compile_resources([broken], bundle, {})
                self.assertFalse((bundle / broken.name).exists())

    def test_resource_compiler_compiles_image_sets_and_loose_images(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        png = b"\x89PNG\r\n\x1a\n" + b"payload"
        metadata = {"info": {"author": "xcode", "version": 1}}
        dark = [{"appearance": "luminosity", "value": "dark"}]

        def folder(directory, contents):
            directory.mkdir(parents=True)
            (directory / "Contents.json").write_text(json.dumps({**metadata, **contents}))
            return directory

        with tempfile.TemporaryDirectory(prefix="nashi-image-sets-") as scratch:
            root = Path(scratch)
            assets = folder(root / "Assets.xcassets", {})
            plain = folder(assets / "Plain", {})
            space = folder(assets / "Space", {"properties": {"provides-namespace": True}})
            inner = folder(space / "Inner", {})
            entries = [{"idiom": "universal", "scale": "1x", "filename": "a.png"},
                       {"idiom": "universal", "scale": "2x"},
                       {"idiom": "universal", "scale": "3x", "filename": "b.png", "appearances": dark}]
            for directory, properties in ((plain / "One.imageset", {}),
                                          (inner / "Two.imageset",
                                           {"template-rendering-intent": "template"})):
                folder(directory, {"images": entries, "properties": properties})
                for name in ("a.png", "b.png"):
                    (directory / name).write_bytes(png + name.encode())
            loose = root / "photo@2x.png"
            loose.write_bytes(png)
            bundle = root / "App.app"
            bundle.mkdir()
            compile_resources([assets, loose], bundle, {})
            variants = [{"scale": 1, "appearance": "any", "filename": "a.png"},
                        {"scale": 3, "appearance": "dark", "filename": "b.png"}]
            for name, intent in (("One", "automatic"), ("Space/Two", "template")):
                record = plistlib.loads((bundle / "NashiImages" / (name + ".plist")).read_bytes())
                self.assertEqual(record, {"renderingIntent": intent, "images": variants})
                self.assertEqual((bundle / "NashiImages" / (name + ".imageset") / "b.png").read_bytes(),
                                 png + b"b.png")
            self.assertEqual((bundle / "photo@2x.png").read_bytes(), png)

    def test_resource_compiler_names_unsupported_images(self):
        compile_resources = runpy.run_path(str(REPOSITORY / "nashi"))["compile_resources"]
        png = b"\x89PNG\r\n\x1a\n"
        metadata = {"info": {"author": "xcode", "version": 1}}
        image = {"idiom": "universal", "scale": "1x", "filename": "a.png"}
        cases = (
            ({"images": [{**image, "idiom": "iphone"}]}, "unsupported image variant"),
            ({"images": [{**image, "scale": "4x"}]}, "unsupported image variant"),
            ({"images": [{**image, "display-gamut": "display-P3"}]}, "unsupported image variant"),
            ({"images": [{**image, "appearances": [{"appearance": "contrast", "value": "high"}]}]},
             "unsupported image variant"),
            ({"images": [image, image]}, "duplicate image variant"),
            ({"images": [{**image, "filename": "a.pdf"}]}, "unsupported image a.pdf"),
            ({"images": [{**image, "filename": "text.png"}]}, "does not hold the image"),
            ({"images": [{**image, "filename": "link.png"}]}, "must be a regular file"),
            ({"images": [image], "properties": {"preserves-vector-representation": True}},
             "unsupported image set properties"),
        )
        for contents, reason in cases:
            with self.subTest(reason=reason, contents=contents), \
                    tempfile.TemporaryDirectory(prefix="nashi-image-sets-") as scratch:
                root = Path(scratch)
                directory = root / "Assets.xcassets/Name.imageset"
                directory.mkdir(parents=True)
                (directory.parent / "Contents.json").write_text(json.dumps(metadata))
                (directory / "Contents.json").write_text(json.dumps({**metadata, **contents}))
                (directory / "a.png").write_bytes(png)
                (directory / "a.pdf").write_bytes(b"%PDF")
                (directory / "text.png").write_text("text")
                (directory / "link.png").symlink_to("a.png")
                bundle = root / "App.app"
                bundle.mkdir()
                with self.assertRaisesRegex(ValueError, reason):
                    compile_resources([directory.parent], bundle, {})
        for kind, reason in (("Name.symbolset", "unsupported asset kind .symbolset"),
                             ("Name.dataset", "unsupported asset kind .dataset"),
                             ("Space/Name.colorset", "unsupported asset kind .colorset in a folder"),
                             ("photo~ipad.png", "device-specific image"),
                             ("photo.tiff", "unsupported resource kind .tiff")):
            with self.subTest(kind=kind), tempfile.TemporaryDirectory(prefix="nashi-image-sets-") as scratch:
                root = Path(scratch)
                bundle = root / "App.app"
                bundle.mkdir()
                if kind.endswith("set"):
                    resource = root / "Assets.xcassets"
                    (resource / kind).mkdir(parents=True)
                    (resource / "Contents.json").write_text(json.dumps(metadata))
                    if "/" in kind:
                        (resource / "Space/Contents.json").write_text(
                            json.dumps({**metadata, "properties": {"provides-namespace": True}}))
                else:
                    resource = root / kind
                    resource.write_bytes(png)
                with self.assertRaisesRegex(ValueError, reason):
                    compile_resources([resource], bundle, {})

    def test_rejects_unsupported_settings_and_resources(self):
        cases = (
            ('swiftSettings: [.define("FEATURE")]', "build settings"),
            ('swiftSettings: [.unsafeFlags(["-D", "FEATURE"])]', "build settings"),
            ('swiftSettings: [.enableUpcomingFeature("ExistentialAny")]', "build settings"),
            ('swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]', "build settings"),
            ('swiftSettings: [.swiftLanguageMode(.v5)]', "build settings"),
            ('linkerSettings: [.linkedLibrary("m")]', "build settings"),
            ('resources: [.copy("Data.txt")]', "resources"),
            ('resources: [.process("Data.txt")]', "resources"),
        )
        for setting, reason in cases:
            with self.subTest(setting=setting), tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
                manifest = MANIFEST.replace('name: "MinimalApp")]', f'name: "MinimalApp", {setting})]')
                package = self.make_package(scratch, manifest)
                if reason == "resources":
                    (package / "Sources/MinimalApp/Data.txt").write_text("resource")
                built = subprocess.run([REPOSITORY / "nashi", "build", package],
                                       capture_output=True, text=True)
                self.assertEqual(built.returncode, 1, built.stderr)
                self.assertEqual(built.stdout, "")
                self.assertIn(f"nashi: app target MinimalApp has unsupported {reason}",
                              built.stderr.splitlines())

    def test_plist_requires_exactly_one_regular_file(self):
        with tempfile.TemporaryDirectory(prefix="nashi-app-") as scratch:
            package = self.make_package(scratch)
            plist = package / "Info.plist"
            original = plist.read_bytes()
            command = [REPOSITORY / "nashi", "build", package]

            def rejected(message):
                result = subprocess.run(command, capture_output=True, text=True)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertIn(message, result.stderr.splitlines())

            plist.unlink()
            for name in (".Info.plist", "info.plist"):
                (package / name).write_bytes(original)
            rejected("nashi: expected one Info.plist at the package root or in the app target")
            for kind in ("symlink", "directory", "fifo"):
                with self.subTest(kind=kind):
                    if kind == "symlink":
                        plist.symlink_to(package / "info.plist")
                    elif kind == "directory":
                        plist.mkdir()
                    else:
                        os.mkfifo(plist)
                    rejected(f"nashi: {plist} must be a regular file")
                    if kind == "directory":
                        plist.rmdir()
                    else:
                        plist.unlink()
            plist.write_bytes(original)
            target_plist = package / "Sources/MinimalApp/Info.plist"
            target_plist.write_bytes(original)
            rejected("nashi: expected one Info.plist at the package root or in the app target")

if __name__ == "__main__":
    unittest.main()
