// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_referenceDate_leap_february(_ r: Recorder) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "GMT")!
    let f = DateComponentsFormatter()
    f.calendar = calendar
    f.unitsStyle = .short
    f.allowedUnits = [.month, .day]
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 97372800)
    r.record("s2592000", f.string(from: TimeInterval(2592000)))
}
