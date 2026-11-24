// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_minimumDaysInFirstWeek_copy_independent(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    cal.locale = Locale(identifier: "en_US")
    var copy = cal
    copy.minimumDaysInFirstWeek = 7
    r.record("original", cal.minimumDaysInFirstWeek)
    r.record("copy", copy.minimumDaysInFirstWeek)
}
