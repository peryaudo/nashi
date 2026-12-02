// SPDX-License-Identifier: Apache-2.0
// T10: a repeating timer with the interval 0.001 whose block runs its mode for 0.05 seconds: the
// greatest depth of nested calls of the block. The block invalidates the timer at its third call.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
    var depth = 0
    var maxDepth = 0
}

func probe_Foundation_RunLoop_t10_reentrant_repeat(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t10_reentrant_repeat.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0.001, repeats: true) { t in
        log.calls += 1
        log.depth += 1
        log.maxDepth = max(log.maxDepth, log.depth)
        if log.calls >= 3 {
            t.invalidate()
        } else {
            _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
        }
        log.depth -= 1
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.4)
    while log.calls < 3 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", log.calls)
    r.record("max_depth", log.maxDepth)
    timer.invalidate()
    keep.invalidate()
}
