// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_symbols_keyword_variants(_ r: Recorder) {
    let identifiers = [
        "es-ES-u-nu-latn", "it-IT-u-nu-arab", "ko-KR-u-nu-arabext", "pt-BR-u-nu-beng",
        "en-GB-u-rg-atzzzz", "es-MX-u-rg-chzzzz",
    ]
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.2f|%E", locale: locale, -7654321, 54321.25, 9876.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
