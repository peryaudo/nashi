// SPDX-License-Identifier: Apache-2.0
// T11 with other inputs: limitDate(forMode:) called once from inside the block of a repeating
// timer (first date the past constant 250, interval 2000) for the mode it fired in, which also
// holds a timer at a far-future constant F: nil or not, equal to F, later than now, at most 2000 s
// after now.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
    var asked = false
    var isNil = false
    var equalsFar = false
    var laterThanNow = false
    var withinIntervalOfNow = false
}

func probe_Foundation_RunLoop_t11_limitDate_in_block_with_other_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t11_limitDate_in_block_with_other_other.Q")
    let far = Date(timeIntervalSinceReferenceDate: 4_100_000_000)
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 250), interval: 2000, repeats: true) { _ in
        log.fired += 1
        guard !log.asked else { return }
        log.asked = true
        let now = Date()
        let limit = RunLoop.current.limitDate(forMode: mode)
        log.isNil = limit == nil
        log.equalsFar = limit == far
        log.laterThanNow = limit.map { $0 > now } ?? false
        log.withinIntervalOfNow = limit.map { $0 <= now.addingTimeInterval(2000) } ?? false
    }
    let keep = Timer(fire: far, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.5)
    while !log.asked && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("asked", log.asked)
    r.record("is_nil", log.isNil)
    r.record("equals_far", log.equalsFar)
    r.record("later_than_now", log.laterThanNow)
    r.record("within_interval_of_now", log.withinIntervalOfNow)
    r.record("fired", log.fired)
    timer.invalidate()
    keep.invalidate()
}
