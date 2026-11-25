// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_copy_keeps_styles(_ r: Recorder) {
    let locale = Locale(identifier: "de_DE")
    let zone = TimeZone(identifier: "Europe/Berlin")!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateStyle = .full
    f.timeStyle = .medium
    let copy = f.copy() as? DateFormatter
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("dateStyleIsFull", copy?.dateStyle == .full)
    r.record("timeStyleIsMedium", copy?.timeStyle == .medium)
    r.record("sameOutput", copy?.string(from: date) == f.string(from: date))
}
