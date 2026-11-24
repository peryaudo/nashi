// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_decode_round_trip_custom_week_settings(_ r: Recorder) {
    var cal = Calendar(identifier: .buddhist)
    cal.timeZone = TimeZone(identifier: "Asia/Bangkok")!
    cal.locale = Locale(identifier: "th_TH")
    cal.firstWeekday = 6
    cal.minimumDaysInFirstWeek = 3
    var same: Bool? = nil
    var sameWeekSettings: Bool? = nil
    do {
        let data = try JSONEncoder().encode(cal)
        let decoded = try JSONDecoder().decode(Calendar.self, from: data)
        same = decoded == cal
        sameWeekSettings = decoded.firstWeekday == cal.firstWeekday && decoded.minimumDaysInFirstWeek == cal.minimumDaysInFirstWeek
    } catch {
        same = nil
    }
    r.record("equal", same)
    r.record("sameWeekSettings", sameWeekSettings)
}
