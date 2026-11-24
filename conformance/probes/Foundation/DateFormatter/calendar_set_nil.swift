// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_calendar_set_nil(_ r: Recorder) {
    let locale = Locale(identifier: "en_US@calendar=buddhist")
    let zone = TimeZone(identifier: "UTC")!
    var hebrew = Calendar(identifier: .hebrew)
    hebrew.locale = locale
    hebrew.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = hebrew
    f.timeZone = zone
    f.calendar = nil
    r.record("isNil", f.calendar == nil)
    r.record("isHebrew", f.calendar?.identifier == .hebrew)
    r.record("isBuddhist", f.calendar?.identifier == .buddhist)
}
