// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_round_trip_week_rules(_ r: Recorder) {
    let locale = Locale(identifier: "en_GB")
    let zone = TimeZone(secondsFromGMT: -7_200)!
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = locale
    calendar.timeZone = zone
    calendar.firstWeekday = 5
    calendar.minimumDaysInFirstWeek = 6

    let formatter = DateFormatter()
    formatter.locale = locale
    formatter.calendar = calendar
    formatter.timeZone = zone
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: formatter, requiringSecureCoding: false)
        let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
        decoder.requiresSecureCoding = false
        let decoded = try decoder.decodeTopLevelObject(forKey: NSKeyedArchiveRootObjectKey) as? DateFormatter
        r.record("decoded", decoded != nil)
        r.record("firstWeekday", decoded?.calendar?.firstWeekday)
        r.record("minimumDaysInFirstWeek", decoded?.calendar?.minimumDaysInFirstWeek)
    } catch {
        r.record("threw", true)
    }
}
