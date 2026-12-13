// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_symbols_other_spellings(_ r: Recorder) {
    let identifiers = [
        "pt-CH", "nl-SR", "es-CR", "en-ZA", "de-AT", "fr-MA", "ar-MA", "hi-IN",
        "es-US", "gsw-LI", "zh-Hant-HK", "sr-Latn-ME",
    ]
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.2f|%E", locale: locale, -7654321, 54321.25, 9876.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
