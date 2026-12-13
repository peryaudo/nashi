// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_hex_float(_ r: Recorder) {
    let locales: [(String, Locale?)] = [
        ("german", Locale(identifier: "de_DE")),
        ("french", Locale(identifier: "fr_FR")),
        ("arabic", Locale(identifier: "ar_EG")),
        ("none", nil),
    ]
    for (key, locale) in locales {
        r.record(key, String(format: "[%a][%A][%.3a][%#a][%12a]", locale: locale, 1.5, 1.5, -1.0, 1.0, 1.5))
    }
}
