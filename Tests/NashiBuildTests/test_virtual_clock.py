# SPDX-License-Identifier: Apache-2.0
"""The one virtual clock of a `nashi run` session and `nashi clock` (docs/spec/NashiHost/VirtualClock.md)."""
import contextlib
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

APP = """import Combine
import Foundation
import QuartzCore
import UIKit

func note(_ line: String) {
    let file = fopen(%(log)s, "a")!
    fputs(line + "\\n", file)
    fclose(file)
}

/// Whole milliseconds since the session began.
func elapsed() -> Int {
    Int((Date().timeIntervalSinceReferenceDate * 1000).rounded()) - 788_961_600_000
}

class ClockDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let button = UIView()
    let label = UILabel()
    var ticks = 0
    var held: [AnyCancellable] = []
    var sources: [any DispatchSourceTimer] = []

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let controller = UIViewController()
        controller.view.backgroundColor = .white
        button.frame = CGRect(x: 50, y: 100, width: 200, height: 44)
        label.frame = button.bounds
        label.text = "Start"
        button.addSubview(label)
        button.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(start)))
        controller.view.addSubview(button)
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        note("launched \\(elapsed())")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { note("launch-after \\(elapsed())") }
        Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { _ in note("thirty \\(elapsed())") }
        return true
    }

    @objc func start() {
        note("tapped \\(elapsed())")
        let uptime = ProcessInfo.processInfo.systemUptime
        let media = CACurrentMediaTime()
        Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { _ in
            MainActor.assumeIsolated {
                note("timer \\(elapsed()) \\(Int(((ProcessInfo.processInfo.systemUptime - uptime) * 1000).rounded())) \\(Int(((CACurrentMediaTime() - media) * 1000).rounded()))")
                self.label.text = "Fired"
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { note("after \\(elapsed())") }
        DispatchQueue.global().asyncAfter(deadline: .now() + 2.5, execute: DispatchWorkItem { @Sendable in note("global \\(elapsed())") })
        _ = Task { @MainActor in
            try await Task.sleep(nanoseconds: 1_000_000_000)
            note("sleep \\(elapsed())")
            try await Task.sleep(for: .milliseconds(500))
            note("sleep-for \\(elapsed())")
        }
        _ = Task { @MainActor in
            try await Task.sleep(for: .milliseconds(1200), tolerance: .seconds(1))
            note("tolerant \\(elapsed())")
        }
        _ = Task { @MainActor in
            try await ContinuousClock().sleep(for: .milliseconds(1700), tolerance: .milliseconds(100))
            note("clock-tolerant \\(elapsed())")
        }
        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(deadline: .now() + 2.2)
        source.setEventHandler { note("source \\(elapsed())") }
        source.resume()
        sources.append(source)
        DispatchQueue.main.schedule(after: DispatchQueue.main.now.advanced(by: .seconds(4))) { note("scheduler \\(elapsed())") }
        let timer = Timer(timeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated {
                self.ticks += 1
                note("tick \\(self.ticks) \\(elapsed())")
            }
        }
        RunLoop.main.add(timer, forMode: .common)
    }
}
UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(ClockDelegate.self))
"""


class VirtualClockTests(unittest.TestCase):
    @contextlib.contextmanager
    def app(self):
        """The app built; gives a function that runs `nashi` and one that reads the log."""
        with tempfile.TemporaryDirectory(prefix="nashi-clock-") as scratch:
            package = test_build.BuildTests.make_package(self, scratch)
            log = Path(scratch) / "clock.log"
            (package / "Sources/MinimalApp/main.swift").write_text(APP % {"log": json.dumps(str(log))})

            def command(*arguments, status=0):
                result = subprocess.run([REPOSITORY / "nashi", *arguments], cwd=package,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, status, result.stderr)
                return result.stdout + result.stderr

            def lines():
                found = log.read_text().splitlines() if log.exists() else []
                log.write_text("")
                return found

            command("build")
            pids = []

            def launch():
                lines()
                session = command("run").strip()
                pids.append(int((package / ".nashi/sessions" / session / "pid").read_text()))

            try:
                yield command, lines, launch
            finally:
                for pid in pids:
                    os.kill(pid, signal.SIGKILL)

    def run_once(self, command, lines, launch):
        launch()
        launched_tree = command("tree")
        launched = lines()
        started = time.monotonic()
        command("tap", "150,122")
        took = time.monotonic() - started
        fired_tree = command("tree")
        return launched_tree, launched, fired_tree, lines(), took

    def test_a_settled_session_is_fast_and_the_same_twice(self):
        with self.app() as (command, lines, launch):
            first = self.run_once(command, lines, launch)
            second = self.run_once(command, lines, launch)
            self.assertEqual(first[:4], second[:4])
            launched_tree, launched, fired_tree, tapped, took = first
            self.assertEqual(launched, ["launched 0", "launch-after 500"])
            # The tap comes at 500 ms; the clock goes to the last deadline within 5 seconds of it.
            # At one deadline a timer of the run loop fires before a block of a queue.
            self.assertEqual(tapped, [
                "tapped 500", "tick 1 1500", "sleep 1500", "tolerant 1700", "sleep-for 2000", "clock-tolerant 2200",
                "tick 2 2500", "after 2500", "source 2700", "global 3000", "timer 3500 3000 3000", "tick 3 3500", "tick 4 4500", "scheduler 4500", "tick 5 5500"])
            self.assertNotIn('"Fired"', launched_tree)
            self.assertIn('"Fired"', fired_tree)
            # A tap that waited the five seconds out in machine time would take longer than this.
            self.assertLess(took, 4)

    def test_manual_mode_moves_only_by_command(self):
        with self.app() as (command, lines, launch):
            launch()
            command("tree")
            self.assertEqual(command("clock"), "time: 2026-01-01T12:00:00.500000Z\nmode: settled\n")
            command("clock", "mode", "manual")
            lines()
            command("tap", "150,122")
            time.sleep(0.5)
            self.assertEqual(lines(), ["tapped 500"])
            command("clock", "advance", "1.5")
            self.assertEqual(lines(), ["tick 1 1500", "sleep 1500", "tolerant 1700", "sleep-for 2000"])
            self.assertEqual(json.loads(command("clock", "--json")),
                             {"time": "2026-01-01T12:00:02Z", "mode": "manual"})
            command("clock", "set", "2026-01-01T12:00:03Z")
            self.assertEqual(lines(), ["clock-tolerant 2200", "tick 2 2500", "after 2500", "source 2700", "global 3000"])
            # Backward changes the time that is read and leaves the timers as far off.
            command("clock", "set", "2026-01-01T11:00:00Z")
            self.assertEqual(lines(), [])
            command("clock", "advance", "0.5")
            self.assertEqual(lines(), ["timer -3599500 3000 3000", "tick 3 -3599500"])
            self.assertEqual(command("clock"), "time: 2026-01-01T11:00:00.500000Z\nmode: manual\n")
            command("clock", "mode", "settled")
            for operation in (("advance", "0"), ("advance", "nan"), ("advance", "1e12"),
                              ("set", "2026-01-01T12:00:00"), ("set", "1969-01-01T00:00:00Z"), ("set", "soon"),
                              ("mode", "fast")):
                command("clock", *operation, status=1)
            self.assertIn("unimplemented", command("clock", "mode", "realtime", status=4))


if __name__ == "__main__":
    unittest.main()
