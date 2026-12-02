// SPDX-License-Identifier: Apache-2.0
// F10: fireDate set on a timer in no loop reads back as the constant set.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f10_set_fire_date_unscheduled(_ r: Recorder) {
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 5, repeats: true) { _ in }
    let date = Date(timeIntervalSinceReferenceDate: 3_000_000_000)
    timer.fireDate = date
    r.record("equal", timer.fireDate == date)
    r.record("seconds", timer.fireDate.timeIntervalSinceReferenceDate)
    timer.invalidate()
}
