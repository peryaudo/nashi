// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_symbols_numbering_systems(_ r: Recorder) {
    let identifiers = [
        "en-US-u-nu-arab", "en-US-u-nu-arabext", "en-US-u-nu-deva", "en-US-u-nu-thai",
        "de-DE-u-nu-arab", "de-DE-u-nu-arabext", "de-DE-u-nu-deva", "de-DE-u-nu-thai",
        "ja-JP-u-nu-arab", "ja-JP-u-nu-hanidec", "fr-CH-u-nu-deva", "ar-EG-u-nu-arabext",
    ]
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
