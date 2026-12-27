// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Drives the current thread's run loop explicitly, which is how a probe lets timers, sources, and
/// queued blocks of the frameworks under test run (PROMPT.md §7.1).
///
/// `turn` never waits. `run(until:timeout:)` and `run(for:)` let real time pass inside the run
/// loop, bounded by the one second a probe may take; they read the time only to know when to
/// stop. A probe must record what happened, never how long it took.
///
/// In the host for the Nashi target the time is the session's virtual clock, which the main run
/// loop moves to each deadline without waiting (docs/spec/NashiHost/VirtualClock.md, "In the probe
/// host"); the areas that `../Linux/runner.py` lists under `MACHINE_CLOCK` keep the machine's.
///
/// A count or a time outside the stated range, or one that is not a number, stops the probe.
public enum ProbeRunLoop {
    /// The most passes one call of `turn` may make.
    public static let passLimit = 10_000

    /// The longest a run may last, in seconds: the time one probe may take.
    public static let longestRun: TimeInterval = 1

    /// Runs the run loop for `passes` passes in the default mode without waiting: each pass handles
    /// what is ready at that moment and returns. `passes` is 0...`passLimit`.
    public static func turn(_ passes: Int = 1) {
        let count = stopOnError { try checked(passes: passes) }
        for _ in 0..<count {
            _ = RunLoop.current.run(mode: .default, before: Date.distantPast)
        }
    }

    /// Runs the run loop in the default mode until `condition` is true, checking it before each
    /// pass. Returns false if `timeout` seconds pass first. `timeout` is 0...`longestRun`; zero
    /// checks the condition once.
    @discardableResult
    public static func run(until condition: () -> Bool, timeout: TimeInterval = 0.5) -> Bool {
        let limit = stopOnError { try checked(seconds: timeout, what: "a timeout") }
        return drive(until: condition, limit: limit)
    }

    /// Runs the run loop in the default mode for `duration` seconds, 0...`longestRun`.
    public static func run(for duration: TimeInterval) {
        let limit = stopOnError { try checked(seconds: duration, what: "a duration") }
        _ = drive(until: { false }, limit: limit)
    }

    static func checked(passes: Int) throws -> Int {
        guard passes >= 0, passes <= passLimit else {
            throw ProbeKitError("ProbeRunLoop: the number of passes must be 0...\(passLimit), not \(passes)")
        }
        return passes
    }

    static func checked(seconds: TimeInterval, what: String) throws -> TimeInterval {
        guard seconds >= 0, seconds <= longestRun else {  // false for NaN
            throw ProbeKitError("ProbeRunLoop: \(what) must be 0...\(longestRun) seconds, not \(seconds)")
        }
        return seconds
    }

    private static func drive(until condition: () -> Bool, limit: TimeInterval) -> Bool {
        // A run loop with nothing attached returns at once instead of waiting. This timer never
        // fires; it only gives the run loop something to wait on.
        let keepAlive = Timer(fire: Date.distantFuture, interval: 0, repeats: false) { _ in }
        RunLoop.current.add(keepAlive, forMode: .default)
        defer { keepAlive.invalidate() }
        let deadline = Date(timeIntervalSinceNow: limit)
        while true {
            if condition() { return true }
            let now = Date()
            if now >= deadline { return false }
            _ = RunLoop.current.run(mode: .default, before: min(deadline, now.addingTimeInterval(0.01)))
        }
    }
}

/// A block the host starts from the main run loop, and whether it has run.
private final class StartedBlock: @unchecked Sendable {
    let body: @MainActor () -> Void
    var hasRun = false

    init(_ body: @escaping @MainActor () -> Void) {
        self.body = body
    }
}

extension RunLoopSet: MainRunLoopStart {
    @MainActor
    static func start(passLimit: Int, _ body: @escaping @MainActor () -> Void) -> Bool {
        let block = StartedBlock(body)
        RunLoop.main.perform {
            MainActor.assumeIsolated {
                block.body()
                block.hasRun = true
            }
        }
        var passes = 0
        while !block.hasRun {
            _ = RunLoop.main.run(mode: .default, before: Date.distantPast)
            passes += 1
            if passes > passLimit {
                return false
            }
        }
        return true
    }
}
