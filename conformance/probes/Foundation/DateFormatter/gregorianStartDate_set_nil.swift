// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_gregorianStartDate_set_nil(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    let original = f.gregorianStartDate
    f.gregorianStartDate = Date(timeIntervalSinceReferenceDate: -7835529600)  // 1752-09-14T00:00:00Z
    f.gregorianStartDate = nil
    r.record("isNil", f.gregorianStartDate == nil)
    r.record("backToOriginal", f.gregorianStartDate == original)
}
