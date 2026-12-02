// SPDX-License-Identifier: Apache-2.0
// B7 with other inputs: two blocks queued for a mode kept non-empty by a repeating timer never due,
// run with a limit 0.45 seconds ahead: the result, the calls, and (margin) whether the call came
// back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_b7_block_ends_run_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b7_block_ends_run_other.Z")
    let log = Log()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_700_000_000), interval: 90, repeats: true) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.perform(inModes: [mode]) { log.calls += 1 }
    RunLoop.current.perform(inModes: [mode]) { log.calls += 1 }
    let limit = Date().addingTimeInterval(0.45)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("calls", log.calls)
    keep.invalidate()
}
