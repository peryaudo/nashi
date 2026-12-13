// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_swiss_separators_french(_ r: Recorder) {
    let cases = [
        ("default", "fr_CH"),
        ("arab", "fr-CH-u-nu-arab"),
        ("arabext", "fr-CH-u-nu-arabext"),
    ]
    for (key, identifier) in cases {
        let locale = Locale(identifier: identifier)
        r.record(key + "Grouping", locale.groupingSeparator)
        r.record(key + "Decimal", locale.decimalSeparator)
        r.record(key + "Formatted", String(format: "%ld|%.1f", locale: locale, 12345, 12345.5))
    }
}
