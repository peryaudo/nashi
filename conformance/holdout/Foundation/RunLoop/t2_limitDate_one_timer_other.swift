// SPDX-License-Identifier: Apache-2.0
// T2 with other inputs: limitDate(forMode:) for a mode with one repeating timer whose fire date is
// a far-future constant with a fraction.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_t2_limitDate_one_timer_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_one_timer_other.Z")
    let date = Date(timeIntervalSinceReferenceDate: 3_500_000_000.5)
    let timer = Timer(fire: date, interval: 10, repeats: true) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    let limit = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", limit == nil)
    r.record("equals_fire_date", limit == date)
    if let limit, limit == date {
        r.record("seconds", limit.timeIntervalSinceReferenceDate)
    }
    timer.invalidate()
}
