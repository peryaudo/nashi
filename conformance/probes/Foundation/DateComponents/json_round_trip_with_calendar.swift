// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_round_trip_with_calendar(_ r: Recorder) {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "GMT")!
    cal.locale = Locale(identifier: "en_US_POSIX")
    let c = DateComponents(calendar: cal, timeZone: TimeZone(identifier: "Asia/Tokyo")!, year: 2024, month: 3)
    let back = try! JSONDecoder().decode(DateComponents.self, from: try! JSONEncoder().encode(c))
    r.record("equal", back == c)
    r.record("calendar", back.calendar?.identifier == .gregorian)
    r.record("zone", back.timeZone?.identifier)
}
