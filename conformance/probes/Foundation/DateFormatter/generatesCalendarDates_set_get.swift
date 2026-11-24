// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_generatesCalendarDates_set_get(_ r: Recorder) {
    let f = DateFormatter()
    f.generatesCalendarDates = true
    let on = f.generatesCalendarDates
    f.generatesCalendarDates = false
    r.record("afterTrue", on)
    r.record("afterFalse", f.generatesCalendarDates)
}
