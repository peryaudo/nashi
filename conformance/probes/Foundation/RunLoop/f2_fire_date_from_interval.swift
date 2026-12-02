// SPDX-License-Identifier: Apache-2.0
// F2: the fire date of a new timer made from the interval 5 lies between the clock read before it
// was made plus 4 seconds and the clock read after plus 6 seconds.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f2_fire_date_from_interval(_ r: Recorder) {
    let before = Date()
    let timer = Timer(timeInterval: 5, repeats: false) { _ in }
    let after = Date()
    r.record("after_lower_bound", timer.fireDate > before.addingTimeInterval(4))
    r.record("before_upper_bound", timer.fireDate < after.addingTimeInterval(6))
    timer.invalidate()
}
