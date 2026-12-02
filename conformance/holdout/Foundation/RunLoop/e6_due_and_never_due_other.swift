// SPDX-License-Identifier: Apache-2.0
// E6 with other inputs: a mode holding a due nonrepeating timer and a repeating one never due, run
// with a limit 0.35 seconds ahead: the result and (margin) whether the call came back before the
// limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e6_due_and_never_due_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e6_due_and_never_due_other.Z")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 100), interval: 0, repeats: false) { _ in log.fired += 1 }
    let other = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_500_000_000), interval: 30, repeats: true) { _ in }
    RunLoop.current.add(other, forMode: mode)
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date().addingTimeInterval(0.35)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("fired", log.fired)
    timer.invalidate()
    other.invalidate()
}
