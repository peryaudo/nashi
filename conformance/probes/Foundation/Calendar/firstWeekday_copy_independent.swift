// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_firstWeekday_copy_independent(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var copy = cal
    copy.firstWeekday = 5
    r.record("original", cal.firstWeekday)
    r.record("copy", copy.firstWeekday)
}
