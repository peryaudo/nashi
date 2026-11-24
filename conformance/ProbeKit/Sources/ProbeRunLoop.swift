// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Drives the current thread's run loop explicitly, which is how a probe lets timers, sources, and
/// queued blocks run. A probe never sleeps and never reads the time itself.
public enum ProbeRunLoop {
    /// Runs the run loop for `passes` passes in the default mode without waiting: each pass handles
    /// what is ready at that moment and returns.
    /// A negative count stops the probe.
    public static func turn(_ passes: Int = 1) {
        if passes < 0 {
            probeKitFailure("ProbeRunLoop: the number of passes cannot be negative (\(passes))")
        }
        for _ in 0..<passes {
            _ = RunLoop.current.run(mode: .default, before: Date.distantPast)
        }
    }

    /// Runs the run loop in the default mode until `condition` is true, checking it before each
    /// pass. Returns false if `timeout` seconds pass first; the default is the one second a probe
    /// may take. A timeout that is not a finite number stops the probe; one of zero or less
    /// checks the condition once.
    @discardableResult
    public static func run(until condition: () -> Bool, timeout: TimeInterval = 1) -> Bool {
        if !timeout.isFinite {
            probeKitFailure("ProbeRunLoop: a timeout of \(timeout) seconds is not a finite time")
        }
        let deadline = Date(timeIntervalSinceNow: timeout)
        while true {
            if condition() { return true }
            let now = Date()
            if now >= deadline { return false }
            let slice = min(deadline, now.addingTimeInterval(0.01))
            if !RunLoop.current.run(mode: .default, before: slice) {
                // A run loop with nothing attached returns at once; only another thread can change the condition.
                Thread.sleep(until: min(deadline, now.addingTimeInterval(0.001)))
            }
        }
    }

    /// Runs the run loop in the default mode for `duration` seconds. A duration that is not a
    /// finite number stops the probe.
    public static func run(for duration: TimeInterval) {
        if !duration.isFinite {
            probeKitFailure("ProbeRunLoop: a duration of \(duration) seconds is not a finite time")
        }
        run(until: { false }, timeout: duration)
    }
}
