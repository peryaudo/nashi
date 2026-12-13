// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_default_non_latin_override(_ r: Recorder) {
    let identifiers = [
        "fa-IR", "fa-IR-u-nu-arabext", "fa-IR-u-nu-arabext-rg-chzzzz",
        "my-MM", "my-MM-u-nu-mymr", "my-MM-u-nu-mymr-rg-dezzzz",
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
