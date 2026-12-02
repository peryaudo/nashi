// SPDX-License-Identifier: Apache-2.0
// T2: limitDate(forMode:) for a mode that holds only an invalidated timer.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_t2_limitDate_invalidated_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t2_limitDate_invalidated_timer.A")
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let timer = Timer(fire: date, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    timer.invalidate()
    let limit = RunLoop.current.limitDate(forMode: mode)
    r.record("is_nil", limit == nil)
    r.record("equals_fire_date", limit == date)
}
