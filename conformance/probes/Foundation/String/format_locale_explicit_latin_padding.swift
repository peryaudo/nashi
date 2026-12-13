// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_explicit_latin_padding(_ r: Recorder) {
    for identifier in ["fr-CH", "fr-CH-u-nu-latn", "en-US-u-nu-latn"] {
        let locale = Locale(identifier: identifier)
        for value in [1.25, -1.25, 1234567.5] {
            let text = String(format: "[%+08.2f][%08.2f][%12.2f][%-12.2f][%012.2f]", locale: locale,
                              value, value, value, value, value)
            r.record("\(identifier) \(value)", text)
        }
    }
}
