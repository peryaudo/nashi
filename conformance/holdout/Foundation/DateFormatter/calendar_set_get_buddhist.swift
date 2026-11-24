// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_set_get_buddhist(_ r: Recorder) {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US")
    var buddhist = Calendar(identifier: .buddhist)
    buddhist.locale = Locale(identifier: "en_US")
    buddhist.timeZone = TimeZone(identifier: "UTC")!
    f.calendar = buddhist
    f.timeZone = TimeZone(identifier: "UTC")!
    r.record("isBuddhist", f.calendar?.identifier == .buddhist)
    r.record("equalsAssigned", f.calendar == buddhist)
}
