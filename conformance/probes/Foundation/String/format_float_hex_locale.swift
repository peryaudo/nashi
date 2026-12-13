// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_float_hex_locale(_ r: Recorder) {
    for id in ["de_DE", "ar_EG"] {
        let loc = Locale(identifier: id)
        let s = String(format: "[%10.2a][%A]", locale: loc, 1.25, -1.5)
        r.record(id, s.unicodeScalars.map { Int($0.value) })
    }
    r.record("special", String(format: "%a %a", locale: Locale(identifier: "de_DE"), Double.infinity, Double.nan))
}
