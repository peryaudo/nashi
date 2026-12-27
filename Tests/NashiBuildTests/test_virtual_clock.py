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

final class Flag: @unchecked Sendable {
    var raised = false
}

/// Runs of the main run loop from inside a block of the main queue, where the session serves no command.
@MainActor func runBlocked() {
    note("tapped \\(elapsed())")
    let mode = RunLoop.Mode("test")
    RunLoop.current.add(Timer(timeInterval: 0.5, repeats: false) { _ in note("own-mode timer \\(elapsed())") }, forMode: mode)
    _ = RunLoop.current.run(mode: mode, before: .distantFuture)
    RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
    note("until \\(elapsed())")
    let flag = Flag()
    DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) { @Sendable in flag.raised = true }
    while !flag.raised {
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05))
    }
    note("flag")
}

/// Each way to ask for a delay, with 50 ms of the machine's time between the `now` and the call.
@MainActor func runPaused() {
    func pause() { usleep(50_000) }
    let dispatch = DispatchTime.now(), continuous = ContinuousClock.now, suspending = SuspendingClock.now
    pause()
    note("stands \\(dispatch == DispatchTime.now()) \\(continuous == ContinuousClock.now) \\(suspending == SuspendingClock.now)")
    var deadline = DispatchTime.now() + .milliseconds(501)
    pause()
    DispatchQueue.main.asyncAfter(deadline: deadline) { note("deadline \\(elapsed())") }
    var wall = DispatchWallTime.now() + .milliseconds(502)
    pause()
    DispatchQueue.main.asyncAfter(wallDeadline: wall) { note("wall-deadline \\(elapsed())") }
    let source = DispatchSource.makeTimerSource(queue: .main)
    deadline = .now() + .milliseconds(503)
    pause()
    source.schedule(deadline: deadline)
    source.setEventHandler { note("source \\(elapsed())") }
    source.resume()
    let wallSource = DispatchSource.makeTimerSource(queue: .main)
    wall = .now() + .milliseconds(504)
    pause()
    wallSource.schedule(wallDeadline: wall)
    wallSource.setEventHandler { note("wall-source \\(elapsed())") }
    wallSource.resume()
    pausedSources = [source, wallSource]
    _ = Task { @MainActor in
        let end = ContinuousClock.now + .milliseconds(505)
        pause()
        try await ContinuousClock().sleep(until: end)
        note("clock \\(elapsed())")
    }
    _ = Task { @MainActor in
        let end = ContinuousClock.now + .milliseconds(506)
        pause()
        try await ContinuousClock().sleep(until: end, tolerance: .seconds(1))
        note("clock-tolerant \\(elapsed())")
    }
    _ = Task { @MainActor in
        let end = SuspendingClock.now + .milliseconds(507)
        pause()
        try await Task.sleep(until: end, clock: .suspending)
        note("suspending \\(elapsed())")
    }
    _ = Task { @MainActor in
        let end = SuspendingClock.now + .milliseconds(508)
        pause()
        try await Task.sleep(until: end, tolerance: .seconds(1), clock: .suspending)
        note("suspending-tolerant \\(elapsed())")
    }
    // The C functions as a C caller binds them: `dispatch_time` takes the wall clock's now from DISPATCH_WALLTIME_NOW.
    func c<T>(_ name: String, as type: T.Type) -> T { unsafeBitCast(dlsym(dlopen(nil, RTLD_NOW), name)!, to: type) }
    let time = c("dispatch_time", as: (@convention(c) (UInt64, Int64) -> UInt64).self)
    let after = c("dispatch_after_f", as: (@convention(c) (UInt64, UnsafeMutableRawPointer, UnsafeMutableRawPointer?,
                                                         @convention(c) (UnsafeMutableRawPointer?) -> Void) -> Void).self)
    let walltimeNow = time(~1, 510_000_000)
    pause()
    after(walltimeNow, c("_dispatch_main_q", as: UnsafeMutableRawPointer.self), nil) { _ in note("walltime-now \\(elapsed())") }
    // These take their `now` themselves.
    _ = Task { @MainActor in
        try await Task.sleep(nanoseconds: 509_000_000)
        note("sleep \\(elapsed())")
    }
    _ = Task { @MainActor in
        try await Task.sleep(for: .milliseconds(511), tolerance: .seconds(1))
        note("sleep-for \\(elapsed())")
    }
    // What waits in the machine's time waits as long there, however far the session's now lies behind.
    func machine() -> Double {
        var time = timespec()
        clock_gettime(CLOCK_MONOTONIC, &time)
        return Double(time.tv_sec) + Double(time.tv_nsec) * 1.0e-9
    }
    // The session's now lies further behind from here on than any limit below; the launch stays short.
    usleep(200_000)
    func waits(_ name: String, _ wait: () -> Bool) {
        let start = machine()
        let timedOut = wait()
        note("\\(name) \\(timedOut) \\(machine() - start >= 0.09)")
    }
    waits("semaphore") { DispatchSemaphore(value: 0).wait(timeout: .now() + 0.1) == .timedOut }
    waits("walltime-now-semaphore") {
        let create = c("dispatch_semaphore_create", as: (@convention(c) (Int) -> UnsafeMutableRawPointer).self)
        let wait = c("dispatch_semaphore_wait", as: (@convention(c) (UnsafeMutableRawPointer, UInt64) -> Int).self)
        return wait(create(0), time(~1, 100_000_000)) != 0
    }
    waits("wall-semaphore") { DispatchSemaphore(value: 0).wait(wallTimeout: .now() + 0.1) == .timedOut }
    waits("group") {
        let group = DispatchGroup()
        group.enter()
        defer { group.leave() }
        return group.wait(timeout: .now() + 0.1) == .timedOut
    }
    // Work that another queue finishes well within the limit, and work nothing runs.
    func item(_ wait: (DispatchWorkItem) -> DispatchTimeoutResult) -> Bool {
        let work = DispatchWorkItem { @Sendable in usleep(100_000) }
        DispatchQueue.global().async(execute: work)
        return wait(work) == .success
    }
    waits("item") { item { $0.wait(timeout: .now() + 30) } }
    waits("wall-item") { item { $0.wait(wallTimeout: .now() + 30) } }
    waits("idle-item") { DispatchWorkItem {}.wait(timeout: .now() + 0.1) == .timedOut }
    waits("idle-wall-item") { DispatchWorkItem {}.wait(wallTimeout: .now() + 0.1) == .timedOut }
    waits("repeating") {
        let fired = DispatchSemaphore(value: 0)
        let repeating = DispatchSource.makeTimerSource(queue: .global())
        repeating.schedule(deadline: .now() + 0.1, repeating: 10)
        repeating.setEventHandler { @Sendable in fired.signal() }
        repeating.resume()
        fired.wait()
        repeating.cancel()
        return true
    }
}

nonisolated(unsafe) var pausedSources: [any DispatchSourceTimer] = []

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
        if CommandLine.arguments.contains("paused") { runPaused() }
        let launchDeadline = DispatchTime.now() + 0.5
        usleep(50_000)
        DispatchQueue.main.asyncAfter(deadline: launchDeadline) { note("launch-after \\(elapsed())") }
        Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { _ in note("thirty \\(elapsed())") }
        return true
    }

    @objc func start() {
        if CommandLine.arguments.contains("blocked") {
            runBlocked()
            return
        }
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


# A program as the probe host drives it: no session and no driver, the main run loop moves the clock.
LOOPS = """import Foundation

let began = Date()
func elapsed() -> Int { Int((Date().timeIntervalSince(began) * 1000).rounded()) }
func machine() -> Double {
    var time = timespec()
    clock_gettime(CLOCK_MONOTONIC, &time)
    return Double(time.tv_sec) + Double(time.tv_nsec) * 1.0e-9
}

_ = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in print("timer \\(elapsed())") }
DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { print("after \\(elapsed())") }
// A thread at work, however long it takes, holds the clock.
DispatchQueue.global().async {
    let end = machine() + 0.3
    while machine() < end {}
    DispatchQueue.main.async { print("thread \\(elapsed())") }
}
Task { @MainActor in
    try await Task.sleep(nanoseconds: 100_000_000)
    print("sleep \\(elapsed())")
}
let started = machine()
RunLoop.current.run(until: Date(timeIntervalSinceNow: 30))
print("end \\(elapsed())")
print(machine() - started < 15 ? "no wait" : "waited")
DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { print("at the limit \\(elapsed())") }
RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
"""


class ProbeHostClockTests(unittest.TestCase):
    def test_the_main_run_loop_moves_the_clock_to_each_deadline(self):
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        with tempfile.TemporaryDirectory(prefix="nashi-loops-") as scratch:
            source, executable = Path(scratch) / "main.swift", Path(scratch) / "loops"
            source.write_text(LOOPS)
            compiled = subprocess.run([flags["swiftc"], "-target", flags["triple"], "-swift-version", "6", *flags["swiftc_flags"],
                                       str(source), *flags["link_flags"], "-o", str(executable)],
                                      capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            result = subprocess.run([executable], env=dict(os.environ, NASHI_CLOCK="loops"),
                                    capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout.splitlines(),
                             ["thread 0", "sleep 100", "timer 200", "after 400", "end 30000", "no wait", "at the limit 30100"])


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

            def launch(*arguments):
                lines()
                session = command("run", *arguments).strip()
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

    def test_the_time_between_a_now_and_the_call_does_not_enter_a_delay(self):
        with self.app() as (command, lines, launch):
            launch("--arg", "paused")
            command("tree")
            self.assertEqual(lines(), [
                "launched 0", "stands true true true", "semaphore true true", "walltime-now-semaphore true true",
                "wall-semaphore true true",
                "group true true", "item true true", "wall-item true true",
                "idle-item true true", "idle-wall-item true true", "repeating true true", "launch-after 500", "deadline 501", "wall-deadline 502",
                "source 503", "wall-source 504", "clock 505", "clock-tolerant 506", "suspending 507",
                "suspending-tolerant 508", "sleep 509", "walltime-now 510", "sleep-for 511"])

    def test_manual_mode_moves_only_by_command(self):
        with self.app() as (command, lines, launch):
            launch()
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
            command("clock", "mode", "realtime")
            self.assertIn("mode: realtime\n", command("clock"))

    def test_a_run_loop_run_from_a_main_queue_block_ends(self):
        with self.app() as (command, lines, launch):
            launch("--arg", "blocked")
            command("tree")
            lines()
            command("tap", "150,122")
            self.assertEqual(lines(), ["tapped 500", "own-mode timer 1000", "until 1100", "flag"])
            # No command can be served while the loop blocks, so it moves a manual clock too.
            command("clock", "mode", "manual")
            before = json.loads(command("clock", "--json"))["time"]
            command("tap", "150,122")
            found = lines()
            self.assertEqual(found[1:], ["own-mode timer %d" % (int(found[0].split()[1]) + 500),
                                         "until %d" % (int(found[0].split()[1]) + 600), "flag"])
            self.assertNotEqual(json.loads(command("clock", "--json"))["time"], before)


if __name__ == "__main__":
    unittest.main()
