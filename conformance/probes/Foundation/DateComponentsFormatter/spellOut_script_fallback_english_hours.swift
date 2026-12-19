// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_script_fallback_english_hours(_ r: Recorder) {
    let locales = [
        "ur", "ur_Arab", "ur_Arab_IN", "ur_Arab_PK", "ur_Aran_IN", "ur_Aran_PK",
        "hi", "hi_IN", "hi_Latn", "hi_Latn_IN",
        "pa", "pa_Guru", "pa_Guru_IN", "pa_Aran_PK",
    ]
    let counts = [0, 21, 1234]
    r.record("hours", counts)
    for locale in locales {
        for suffix in ["", "@numbers=latn", "@numbers=arab", "@numbers=arabext", "@numbers=deva"] {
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
