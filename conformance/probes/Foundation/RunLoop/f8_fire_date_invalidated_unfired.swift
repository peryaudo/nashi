// SPDX-License-Identifier: Apache-2.0
// F8: fireDate of a timer made with the constant F and invalidated before it ever fired.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f8_fire_date_invalidated_unfired(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let timer = Timer(fire: date, interval: 0, repeats: false) { _ in }
    timer.invalidate()
    r.record("equal", timer.fireDate == date)
    r.record("within_1ms", abs(timer.fireDate.timeIntervalSince(date)) < 0.001)
}
