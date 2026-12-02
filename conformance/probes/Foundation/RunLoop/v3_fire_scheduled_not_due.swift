// SPDX-License-Identifier: Apache-2.0
// V3: fire() on a scheduled nonrepeating timer due 0.02 seconds later: one call, invalid after, and
// no second call in a run of 0.1 seconds.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_v3_fire_scheduled_not_due(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v3_fire_scheduled_not_due.A")
    let log = Log()
    let timer = Timer(fire: Date().addingTimeInterval(0.02), interval: 0, repeats: false) { _ in log.calls += 1 }
    RunLoop.current.add(timer, forMode: mode)
    timer.fire()
    r.record("calls_after_fire", log.calls)
    r.record("isValid_after_fire", timer.isValid)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: end)
    }
    r.record("calls_after_run", log.calls)
    timer.invalidate()
    keep.invalidate()
}
