// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_explicit_latin_hex_float(_ r: Recorder) {
    for identifier in ["fr-CH", "fr-CH-u-nu-latn", "de-DE", "de-DE-u-nu-latn"] {
        let locale = Locale(identifier: identifier)
        for value in [1.5, -0.1] {
            let text = String(format: "[%a][%A][%+012.2a][%14.2A]", locale: locale, value, value, value, value)
            r.record("\(identifier) \(value)", text)
        }
    }
}
