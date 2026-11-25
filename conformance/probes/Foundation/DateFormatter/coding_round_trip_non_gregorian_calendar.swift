// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_round_trip_non_gregorian_calendar(_ r: Recorder) {
    let locale = Locale(identifier: "en_US")
    let zone = TimeZone(identifier: "UTC")!
    var calendar = Calendar(identifier: .buddhist)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "G y MMMM d HH:mm"
    var decoded: DateFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
        unarchiver.requiresSecureCoding = false
        decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? DateFormatter
    }
    let date = Date(timeIntervalSinceReferenceDate: 299950245)  // 2010-07-04T15:30:45Z
    r.record("calendarIsBuddhist", decoded?.calendar?.identifier == .buddhist)
    r.record("original", f.string(from: date))
    r.record("decoded", decoded?.string(from: date))
}
