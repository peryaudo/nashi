// SPDX-License-Identifier: Apache-2.0
// T11: limitDate(forMode:) called once from inside the block of a nonrepeating timer (date the
// past constant 0) that is alone in the mode it fired in: nil or not (does the firing timer still
// count while its block runs?), later than now.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
    var asked = false
    var isNil = false
    var laterThanNow = false
    var withinIntervalOfNow = false
}

func probe_Foundation_RunLoop_t11_limitDate_in_block_nonrepeating(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t11_limitDate_in_block_nonrepeating.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.fired += 1
        guard !log.asked else { return }
        log.asked = true
        let now = Date()
        let limit = RunLoop.current.limitDate(forMode: mode)
        log.isNil = limit == nil
        log.laterThanNow = limit.map { $0 > now } ?? false
        log.withinIntervalOfNow = limit.map { $0 <= now.addingTimeInterval(1000) } ?? false
    }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.5)
    while !log.asked && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("asked", log.asked)
    r.record("is_nil", log.isNil)
    r.record("later_than_now", log.laterThanNow)
    r.record("within_interval_of_now", log.withinIntervalOfNow)
    r.record("fired", log.fired)
    timer.invalidate()
}
