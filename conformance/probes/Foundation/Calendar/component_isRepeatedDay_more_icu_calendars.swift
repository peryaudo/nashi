// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_component_isRepeatedDay_more_icu_calendars(_ r: Recorder) {
    let ids: [(String, Calendar.Identifier)] = [
        ("coptic", .coptic), ("ethiopicAmeteMihret", .ethiopicAmeteMihret),
        ("ethiopicAmeteAlem", .ethiopicAmeteAlem), ("indian", .indian),
        ("buddhist", .buddhist), ("republicOfChina", .republicOfChina),
        ("islamicTabular", .islamicTabular), ("iso8601", .iso8601),
        ("vietnamese", .vietnamese), ("bangla", .bangla), ("malayalam", .malayalam),
        ("odia", .odia), ("tamil", .tamil)
    ]
    for (k, id) in ids {
        var cal = Calendar(identifier: id)
        cal.timeZone = TimeZone(identifier: "UTC")!
        cal.locale = Locale(identifier: "en_US")
        let dc = cal.dateComponents([.day, .isRepeatedDay], from: Date(timeIntervalSinceReferenceDate: 741960000))  // 2023-07-01T12:00:00Z
        r.record("\(k)_day", dc.day)
        r.record("\(k)_flag", dc.isRepeatedDay)
    }
}
