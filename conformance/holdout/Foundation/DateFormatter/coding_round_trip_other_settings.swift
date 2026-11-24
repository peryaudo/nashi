// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_coding_round_trip_other_settings(_ r: Recorder) {
    let locale = Locale(identifier: "ja_JP")
    let zone = TimeZone(identifier: "Asia/Tokyo")!
    var calendar = Calendar(identifier: .japanese)
    calendar.locale = locale
    calendar.timeZone = zone
    let f = DateFormatter()
    f.locale = locale
    f.calendar = calendar
    f.timeZone = zone
    f.dateFormat = "Gy年M月d日 HH:mm"
    var decoded: DateFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
        unarchiver.requiresSecureCoding = false
        decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? DateFormatter
    }
    let date = Date(timeIntervalSinceReferenceDate: -31622401)  // 1999-12-31T23:59:59Z
    r.record("dateFormat", decoded?.dateFormat)
    r.record("locale", decoded?.locale?.identifier)
    r.record("timeZone", decoded?.timeZone?.identifier)
    r.record("sameOutput", decoded?.string(from: date) == f.string(from: date))
}
