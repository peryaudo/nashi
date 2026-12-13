// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_swiss_separators_german(_ r: Recorder) {
    let cases = [
        ("default", "de_CH"),
        ("arab", "de-CH-u-nu-arab"),
        ("arabext", "de-CH-u-nu-arabext"),
    ]
    for (key, identifier) in cases {
        let locale = Locale(identifier: identifier)
        r.record(key + "Grouping", locale.groupingSeparator)
        r.record(key + "Decimal", locale.decimalSeparator)
        r.record(key + "Formatted", String(format: "%ld|%.1f", locale: locale, 12345, 12345.5))
    }
}
