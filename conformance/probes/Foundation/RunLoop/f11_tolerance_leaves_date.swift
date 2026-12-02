// SPDX-License-Identifier: Apache-2.0
// F11: setting tolerance changes neither fireDate nor timeInterval.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f11_tolerance_leaves_date(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let timer = Timer(fire: date, interval: 5, repeats: true) { _ in }
    timer.tolerance = 2
    r.record("fireDate_unchanged", timer.fireDate == date)
    r.record("timeInterval", timer.timeInterval)
    timer.invalidate()
}
