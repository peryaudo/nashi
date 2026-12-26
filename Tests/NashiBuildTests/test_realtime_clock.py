# SPDX-License-Identifier: Apache-2.0
"""`nashi clock mode realtime` on a running session (docs/spec/NashiHost/VirtualClock.md)."""
import contextlib
import datetime
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time
import unittest

import test_build
from test_build import HANG_LIMIT, REPOSITORY

APP = """import AVFAudio
import Foundation
import SwiftUI

func note(_ line: String) {
    let file = fopen(%(log)s, "a")!
    fputs(line + "\\n", file)
    fclose(file)
}

/// Whole milliseconds since the session began.
func elapsed() -> Int {
    Int((Date().timeIntervalSinceReferenceDate * 1000).rounded()) - 788_961_600_000
}

/// Six seconds of silence, mono 16-bit at 8000 Hz.
func silence() -> Data {
    var data = Data()
    func put(_ value: Int, _ count: Int) {
        for i in 0..<count { data.append(UInt8(truncatingIfNeeded: value >> (8 * i))) }
    }
    data.append(contentsOf: Array("RIFF".utf8)); put(36 + 96000, 4)
    data.append(contentsOf: Array("WAVEfmt ".utf8)); put(16, 4); put(1, 2); put(1, 2); put(8000, 4)
    put(16000, 4); put(2, 2); put(16, 2)
    data.append(contentsOf: Array("data".utf8)); put(96000, 4)
    data.append(Data(count: 96000))
    return data
}

@MainActor enum Held {
    static var players: [AVAudioPlayer] = []
    static var waits = -1
}

/// Puts the count of the real waits the session's clock has taken between deadlines where the test reads it.
@MainActor func noteWaits() {
    let address = dlsym(dlopen(nil, RTLD_NOW), "_NashiSessionSteppingWaits")!
    let waits = unsafeBitCast(address, to: (@convention(c) () -> Int).self)()
    guard waits != Held.waits else { return }
    Held.waits = waits
    let file = fopen(%(waits)s + ".new", "w")!
    fputs("\\(waits)", file)
    fclose(file)
    precondition(rename(%(waits)s + ".new", %(waits)s) == 0)
}

@MainActor func start() {
    let player = try! AVAudioPlayer(data: silence())
    precondition(player.play())
    note("tapped \\(elapsed())")
    Held.players.append(player)
    for second in 1...3 {
        Timer.scheduledTimer(withTimeInterval: Double(second), repeats: false) { _ in
            MainActor.assumeIsolated {
                note("audio \\(second * 1000) \\(elapsed()) \\(Int((Held.players[0].currentTime * 1000).rounded()))")
            }
        }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { note("after 2000 \\(elapsed())") }
    Task { @MainActor in
        try await Task.sleep(for: .milliseconds(1500))
        note("sleep 1500 \\(elapsed())")
    }
}

/// A timer and a chain of blocks that are due again whenever the clock is looked at.
@MainActor func keepBusy() {
    Timer.scheduledTimer(withTimeInterval: 0.001, repeats: true) { _ in
        MainActor.assumeIsolated { noteWaits() }
    }
    again()
}

@MainActor func again() {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.001) { MainActor.assumeIsolated { again() } }
}

struct Screen: View {
    @State private var moved = false
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white
            Color.blue.frame(width: 200, height: 50).onTapGesture {
                start()
                withAnimation(.linear(duration: 8)) { moved = true }
            }
            .padding(.leading, 50).padding(.top, 100)
            Color(red: 1, green: 0, blue: 0).frame(width: 40, height: 40).offset(x: moved ? 200 : 0, y: 300)
        }
        .ignoresSafeArea()
        .onAppear { if CommandLine.arguments.contains("busy") { keepBusy() } }
    }
}

struct ClockApp: App {
    var body: some Scene { WindowGroup { Screen() } }
}
ClockApp.main()
"""

# What a loaded machine may add to the time at which something due is run or drawn, in seconds.
LATE = 1.0


class RealtimeClockTests(unittest.TestCase):
    @contextlib.contextmanager
    def app(self):
        """The app built; gives a function that runs `nashi`, one that reads the log and one that launches,
        which gives the file of the app's count of the clock's waits, written where something keeps it busy."""
        with tempfile.TemporaryDirectory(prefix="nashi-realtime-") as scratch:
            package = test_build.BuildTests.make_package(self, scratch)
            log = Path(scratch) / "clock.log"
            waits = Path(scratch) / "waits"
            (package / "Sources/MinimalApp/main.swift").write_text(APP % {"log": json.dumps(str(log)),
                                                                   "waits": json.dumps(str(waits))})

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            def lines():
                return [line.split() for line in log.read_text().splitlines()] if log.exists() else []

            command("build")
            pids = []

            def launch(*arguments):
                log.write_text("")
                waits.unlink(missing_ok=True)
                session = command("run", *arguments).strip()
                pids.append(int((package / ".nashi/sessions" / session / "pid").read_text()))
                return waits

            try:
                yield command, lines, launch
            finally:
                for pid in pids:
                    os.kill(pid, signal.SIGKILL)

    def read_clock(self, command):
        """The session's time in seconds and its mode, with the machine's time before and after the reading."""
        before = time.monotonic()
        report = json.loads(command("clock", "--json"))
        after = time.monotonic()
        return datetime.datetime.fromisoformat(report["time"]).timestamp(), report["mode"], before, after

    def assert_follows(self, earlier, later, moved=0.0):
        """Between two readings the clock went as far as the machine's, and `moved` further."""
        # A hundredth of a second for the two clocks' own rounding.
        self.assertGreaterEqual(later[0] - earlier[0] - moved, later[2] - earlier[3] - 0.01)
        self.assertLessEqual(later[0] - earlier[0] - moved, later[3] - earlier[2] + 0.01)

    def red_edge(self, command, directory):
        """The left edge of the red square, in points, with the machine's time before and after the picture."""
        image = directory / "screen.png"
        before = time.monotonic()
        command("screenshot", "-o", str(image))
        after = time.monotonic()
        pixel = test_build.png_pixels(image.read_bytes())
        return next(x for x in range(1200) if pixel(x, 960) == (255, 0, 0)) / 3, before, after

    def test_timers_and_audio_advance_without_a_command(self):
        with self.app() as (command, lines, launch):
            launch()
            command("clock", "mode", "realtime")
            tap_began = time.monotonic()
            command("tap", "150,125")
            time.sleep(4)
            # Read before any further command.
            found = lines()
            seen = time.monotonic() - tap_began
            tapped = int(found[0][1])
            self.assertEqual(sorted(line[0] + " " + line[1] for line in found[1:]),
                             ["after 2000", "audio 1000", "audio 2000", "audio 3000", "sleep 1500"])
            for line in found[1:]:
                due, ran = int(line[1]), int(line[2]) - tapped
                self.assertGreaterEqual(ran, due - 10, line)
                self.assertLessEqual(ran, min(due + LATE * 1000, seen * 1000), line)
                if line[0] == "audio":
                    self.assertAlmostEqual(int(line[3]), ran, delta=20, msg=str(line))

    def test_an_animation_advances_without_a_command(self):
        with self.app() as (command, lines, launch), tempfile.TemporaryDirectory(prefix="nashi-shots-") as shots:
            launch()
            command("clock", "mode", "realtime")
            tap_began = time.monotonic()
            command("tap", "150,125")
            tap_ended = time.monotonic()
            edges = []
            # The square crosses 200 points in 8 seconds. A picture shows a moment between its start and end.
            for wait in (0.5, 0.5):
                time.sleep(wait)
                x, shot_began, shot_ended = self.red_edge(command, Path(shots))
                self.assertGreaterEqual(x, min(200, 25 * (shot_began - tap_ended - LATE)) - 1)
                self.assertLessEqual(x, min(200, 25 * (shot_ended - tap_began)) + 1)
                edges.append(x)
            self.assertLess(0, edges[0])
            self.assertLess(edges[0], edges[1])

    def test_the_clock_follows_the_machines_and_goes_on_from_where_it_was(self):
        with self.app() as (command, lines, launch):
            launch()
            command("clock", "mode", "realtime")
            first = self.read_clock(command)
            self.assertEqual(first[1], "realtime")
            time.sleep(1.5)
            second = self.read_clock(command)
            self.assert_follows(first, second)
            command("clock", "advance", "100")
            third = self.read_clock(command)
            self.assertEqual(third[1], "realtime")
            self.assert_follows(second, third, moved=100)

            command("clock", "mode", "settled")
            stopped = self.read_clock(command)
            self.assertEqual(stopped[1], "settled")
            self.assertGreaterEqual(stopped[0], third[0])
            self.assertLessEqual(stopped[0] - third[0], stopped[3] - third[2] + 0.01)
            time.sleep(1)
            self.assertEqual(self.read_clock(command)[0], stopped[0])
            command("clock", "mode", "realtime")
            resumed = self.read_clock(command)
            self.assertGreaterEqual(resumed[0], stopped[0])
            self.assertLessEqual(resumed[0] - stopped[0], resumed[3] - stopped[3] + 0.01)

    def test_commands_return_while_something_is_always_due(self):
        # A command that waited for the clock to rest would never answer here, and `command` fails one that
        # does not. How long they take is the machine's: nothing here limits it.
        with self.app() as (command, lines, launch), tempfile.TemporaryDirectory(prefix="nashi-shots-") as shots:
            waits = launch("--arg", "busy")
            command("clock", "mode", "realtime")
            first = self.read_clock(command)
            command("tap", "150,125")
            command("tree")
            self.red_edge(command, Path(shots))
            waited = int(waits.read_text())
            command("clock", "advance", "5")
            self.assertEqual(self.red_edge(command, Path(shots))[0], 200)
            later = self.read_clock(command)
            # The timer is due at each of 5000 milliseconds. A wait of real time for each of them would be
            # work of the advance that no processor shortens. The blocks, one in 10 ms, still take one each.
            waited = int(waits.read_text()) - waited
            self.assertGreater(waited, 0)
            self.assertLess(waited, 5000)
            self.assert_follows(first, later, moved=5)
            self.assertEqual([line[0] for line in lines()][:1], ["tapped"])
            command("clock", "mode", "settled")

    def test_a_repeated_run_in_settled_mode_gives_the_same_tree(self):
        with self.app() as (command, lines, launch), tempfile.TemporaryDirectory(prefix="nashi-shots-") as shots:
            runs = []
            for _ in range(2):
                launch()
                before = command("tree"), self.red_edge(command, Path(shots))[0]
                command("tap", "150,125")
                after = command("tree"), self.red_edge(command, Path(shots))[0]
                runs.append((before, after, command("clock"), lines()))
            self.assertEqual(runs[0], runs[1])
            # The animation is settled before the picture is taken.
            self.assertEqual((runs[0][0][1], runs[0][1][1]), (0, 200))
            self.assertIn("mode: settled", runs[0][2])


if __name__ == "__main__":
    unittest.main()
