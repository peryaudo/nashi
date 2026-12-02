// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode with one timer whose fire date is a far-future constant.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_t2_limitDate_one_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_one_timer.A")
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let timer = Timer(fire: date, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    let limit = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", limit == nil)
    r.record("equals_fire_date", limit == date)
    if let limit, limit == date {
        r.record("seconds", limit.timeIntervalSinceReferenceDate)
    }
    timer.invalidate()
}
