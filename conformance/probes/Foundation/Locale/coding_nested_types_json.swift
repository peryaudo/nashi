// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_coding_nested_types_json(_ r: Recorder) {
    func json<T: Encodable>(_ v: T) -> String? {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        return (try? e.encode([v])).flatMap { String(data: $0, encoding: .utf8) }
    }
    var comps = Locale.Components(identifier: "en_US")
    comps.hourCycle = .zeroToTwentyThree
    r.record("Components", json(comps))
    r.record("Language", json(Locale.Language(identifier: "zh-Hant-TW")))
    r.record("LanguageComponents", json(Locale.Language.Components(identifier: "zh-Hant-TW")))
    r.record("LanguageCode", json(Locale.LanguageCode("en")))
    r.record("Region", json(Locale.Region("US")))
    r.record("Script", json(Locale.Script("Latn")))
    r.record("Currency", json(Locale.Currency("usd")))
    r.record("Variant", json(Locale.Variant("POSIX")))
    r.record("Subdivision", json(Locale.Subdivision("uszzzz")))
    r.record("Collation", json(Locale.Collation("phonebook")))
    r.record("NumberingSystem", json(Locale.NumberingSystem("latn")))
    r.record("MeasurementSystem", json(Locale.MeasurementSystem.metric))
    r.record("Weekday", json(Locale.Weekday.monday))
    r.record("HourCycle", json(Locale.HourCycle.zeroToTwentyThree))
    r.record("Category", json(Locale.Region.Category.continent))
}
