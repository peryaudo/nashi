// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_spellOut_script_fallback_adlam_hours(_ r: Recorder) {
    let locales = [
        "ff", "ff_Latn", "ff_Latn_GN",
        "ff_Adlm", "ff_Adlm_BF", "ff_Adlm_CM", "ff_Adlm_GH", "ff_Adlm_GM",
        "ff_Adlm_GN", "ff_Adlm_GW", "ff_Adlm_LR", "ff_Adlm_MR", "ff_Adlm_NE",
        "ff_Adlm_NG", "ff_Adlm_SL", "ff_Adlm_SN",
    ]
    let counts = [0, 21, 1234]
    r.record("hours", counts)
    for locale in locales {
        for suffix in ["", "@numbers=latn", "@numbers=adlm", "@numbers=arab"] {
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
