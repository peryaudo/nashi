// SPDX-License-Identifier: Apache-2.0
// B7: whether running a queued block ends a run: a mode kept non-empty by a timer never due, one
// block queued for it, run with a limit 0.4 seconds ahead: the result, the calls, and (margin)
// whether the call came back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_b7_block_ends_run(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b7_block_ends_run.A")
    let log = Log()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.perform(inModes: [mode]) { log.calls += 1 }
    let limit = Date().addingTimeInterval(0.4)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("calls", log.calls)
    keep.invalidate()
}
