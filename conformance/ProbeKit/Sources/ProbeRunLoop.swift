// SPDX-License-Identifier: Apache-2.0

import Foundation
#if os(Linux)
import Glibc
#endif

/// Drives the current thread's run loop explicitly, which is how a probe lets timers, sources, and
/// queued blocks of the frameworks under test run (PROMPT.md §7.1).
///
/// `turn` never waits. `run(until:timeout:)` and `run(for:)` let real time pass inside the run
/// loop, bounded by the one second a probe may take; they read the time only to know when to
/// stop. A probe must record what happened, never how long it took.
///
/// A probe host can run at a lower CPU priority than its neighbours (harness/run-priority.md). On
/// Linux, a run therefore lasts longer by the time a thread of the process spent ready to run with
/// no CPU since it began, by at most `starvationCredit` times what was asked for.
///
/// A count or a time outside the stated range, or one that is not a number, stops the probe.
public enum ProbeRunLoop {
    /// The most passes one call of `turn` may make.
    public static let passLimit = 10_000

    /// The longest a run may last, in seconds: the time one probe may take.
    public static let longestRun: TimeInterval = 1

    /// The most a wait for a CPU adds to a run, in times its timeout or duration.
    static let starvationCredit = 2.0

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

    /// The seconds each thread of the process has spent ready to run with no CPU, by thread;
    /// empty where the system does not say, which leaves every run as long as asked for.
    static func runQueueWaits() -> [String: TimeInterval] {
        var waits: [String: TimeInterval] = [:]
        #if os(Linux)
        guard let threads = opendir("/proc/self/task") else { return waits }
        defer { closedir(threads) }
        while let entry = readdir(threads) {
            let thread = withUnsafeBytes(of: entry.pointee.d_name) {
                String(decoding: $0.prefix(while: { $0 != 0 }), as: UTF8.self)
            }
            guard thread.first != ".", let file = fopen("/proc/self/task/\(thread)/schedstat", "r") else { continue }
            defer { fclose(file) }
            var line = [CChar](repeating: 0, count: 128)
            guard fgets(&line, 128, file) != nil else { continue }
            // Time on a CPU, time waiting for one (both in nanoseconds), and the number of turns.
            let fields = line.prefix(while: { $0 != 0 }).split(whereSeparator: { $0 == 32 || $0 == 10 })
            if fields.count == 3, let waited = UInt64(String(decoding: fields[1].map { UInt8(bitPattern: $0) }, as: UTF8.self)) {
                waits[thread] = Double(waited) / 1e9
            }
        }
        #endif
        return waits
    }

    /// The longest any one thread has waited for a CPU since `before` was read.
    static func longestWait(since before: [String: TimeInterval]) -> TimeInterval {
        runQueueWaits().reduce(0) { max($0, $1.value - (before[$1.key] ?? 0)) }
    }

    static func drive(until condition: () -> Bool, limit: TimeInterval,
                      starved: (([String: TimeInterval]) -> TimeInterval) = longestWait(since:)) -> Bool {
        // A run loop with nothing attached returns at once instead of waiting. This timer never
        // fires; it only gives the run loop something to wait on.
        let keepAlive = Timer(fire: Date.distantFuture, interval: 0, repeats: false) { _ in }
        RunLoop.current.add(keepAlive, forMode: .default)
        defer { keepAlive.invalidate() }
        let before = runQueueWaits()
        let deadline = Date(timeIntervalSinceNow: limit)
        while true {
            if condition() { return true }
            let now = Date()
            var end = deadline
            if now >= deadline {
                end += min(max(0, starved(before)), starvationCredit * limit)
                if now >= end { return false }
            }
            _ = RunLoop.current.run(mode: .default, before: min(end, now.addingTimeInterval(0.01)))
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
