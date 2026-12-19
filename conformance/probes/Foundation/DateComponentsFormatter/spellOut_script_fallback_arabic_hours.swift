// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_script_fallback_arabic_hours(_ r: Recorder) {
    let locales = [
        "ms", "ms_MY", "ms_BN", "ms_Arab", "ms_Arab_BN", "ms_Arab_MY",
        "pa", "pa_Guru", "pa_Arab", "pa_Arab_PK",
    ]
    let counts = [0, 21, 1234]
    r.record("hours", counts)
    for locale in locales {
        for suffix in ["", "@numbers=latn", "@numbers=arab", "@numbers=arabext"] {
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
