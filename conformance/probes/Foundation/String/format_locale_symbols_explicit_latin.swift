// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_symbols_explicit_latin(_ r: Recorder) {
    let identifiers = [
        "en-US-u-nu-latn", "de-DE-u-nu-latn", "fr-FR-u-nu-latn", "de-CH-u-nu-latn",
        "it-CH-u-nu-latn", "ar-EG-u-nu-latn", "fa-IR-u-nu-latn", "bn-BD-u-nu-latn",
    ]
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
