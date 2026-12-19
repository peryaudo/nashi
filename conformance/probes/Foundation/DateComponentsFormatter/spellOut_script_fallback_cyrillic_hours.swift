// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_script_fallback_cyrillic_hours(_ r: Recorder) {
    let locales = [
        "az", "az_Latn", "az_Latn_AZ", "az_Cyrl", "az_Cyrl_AZ",
        "bs", "bs_Latn", "bs_Latn_BA", "bs_Cyrl", "bs_Cyrl_BA",
    ]
    let counts = [0, 21, 1234]
    r.record("hours", counts)
    for locale in locales {
        for suffix in ["", "@numbers=latn", "@numbers=arab"] {
            let id = locale + suffix
            var calendar = Calendar(identifier: .gregorian)
            calendar.locale = Locale(identifier: id)
            calendar.timeZone = TimeZone(identifier: "GMT")!
            let formatter = DateComponentsFormatter()
            formatter.calendar = calendar
            formatter.referenceDate = Date(timeIntervalSinceReferenceDate: 0)
            formatter.unitsStyle = .spellOut
            formatter.allowedUnits = [.hour]
            r.record(id, counts.map { formatter.string(from: DateComponents(hour: $0)) })
        }
    }
}
