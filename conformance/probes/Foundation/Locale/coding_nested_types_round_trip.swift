// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_nested_types_round_trip(_ r: Recorder) {
    func trip<T: Codable & Equatable>(_ v: T) -> Bool? {
        guard let d = try? JSONEncoder().encode([v]) else { return nil }
        return (try? JSONDecoder().decode([T].self, from: d))?.first == v
    }
    r.record("Components", trip(Locale.Components(identifier: "en_US@fw=mon")))
    r.record("Language", trip(Locale.Language(identifier: "zh-Hant-TW")))
    r.record("LanguageComponents", trip(Locale.Language.Components(identifier: "zh-Hant-TW")))
    r.record("LanguageCode", trip(Locale.LanguageCode("en")))
    r.record("Region", trip(Locale.Region("US")))
    r.record("Script", trip(Locale.Script("Latn")))
    r.record("Currency", trip(Locale.Currency("usd")))
    r.record("Variant", trip(Locale.Variant("POSIX")))
    r.record("Subdivision", trip(Locale.Subdivision("uszzzz")))
    r.record("Collation", trip(Locale.Collation("phonebook")))
    r.record("NumberingSystem", trip(Locale.NumberingSystem("latn")))
    r.record("MeasurementSystem", trip(Locale.MeasurementSystem.us))
    r.record("Weekday", trip(Locale.Weekday.friday))
    r.record("HourCycle", trip(Locale.HourCycle.oneToTwelve))
    r.record("Category", trip(Locale.Region.Category.grouping))
}
