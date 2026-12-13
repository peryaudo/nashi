// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_weekday_hour_cycle_values(_ r: Recorder) {
    let days: [Locale.Weekday] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
    r.record("weekdays", days.map { "\($0)=\($0.rawValue)" })
    let cycles: [Locale.HourCycle] = [.zeroToEleven, .oneToTwelve, .zeroToTwentyThree, .oneToTwentyFour]
    r.record("cycles", cycles.map { "\($0)=\($0.rawValue)" })
    r.record("weekdayInit", [Locale.Weekday(rawValue: 1) != nil, Locale.Weekday(rawValue: 7) != nil, Locale.Weekday(rawValue: 0) != nil, Locale.Weekday(rawValue: 8) != nil])
    r.record("identifierTypes", [Locale.IdentifierType.icu, .bcp47, .cldr].map { "\($0)" })
    r.record("languageCodeTypes", [Locale.LanguageCode.IdentifierType.alpha2, .alpha3].map { "\($0)" })
}
