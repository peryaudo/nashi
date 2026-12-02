// SPDX-License-Identifier: Apache-2.0
// F10: a repeating timer whose block sets its own fireDate to a far-future constant: fireDate read
// inside the block after the assignment, after the block returned, and after the run.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
    var inside = false
}

func probe_Foundation_RunLoop_f10_set_fire_date_in_block(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f10_set_fire_date_in_block.A")
    let target = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 1000, repeats: true) { t in
        log.fired += 1
        t.fireDate = target
        log.inside = t.fireDate == target
    }
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    let afterBlock = timer.fireDate == target
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
    r.record("fired", log.fired)
    r.record("inside_after_set", log.inside)
    r.record("after_block", afterBlock)
    r.record("after_run", timer.fireDate == target)
    timer.invalidate()
    keep.invalidate()
}
