// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_script_spellings_overrides(_ r: Recorder) {
    let identifiers = [
        "sr-Latn-RS-u-nu-arab-rg-chzzzz", "sr_Latn_RS@numbers=arab;rg=chzzzz",
        "sr-Latn-RS-u-nu-latn-rg-chzzzz", "sr_Latn_RS@numbers=latn;rg=chzzzz",
        "zh-Hant-TW-u-nu-arabext-rg-dezzzz", "zh_Hant_TW@numbers=arabext;rg=dezzzz",
        "pa-Arab-PK-u-nu-latn-rg-inzzzz", "pa_Arab_PK@numbers=latn;rg=inzzzz",
    ]
    func scalars(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        r.record(identifier + " grouping", locale.groupingSeparator.map(scalars))
        r.record(identifier + " decimal", locale.decimalSeparator.map(scalars))
        let text = String(format: "%ld|%.1f|%e", locale: locale, -123456789, 12345.5, 1234.5)
        r.record(identifier + " fields", scalars(text))
    }
}
