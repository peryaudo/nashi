// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_swiss_french_separators(_ r: Recorder) {
    let text = String(format: "%.2f", locale: Locale(identifier: "fr_CH@numbers=latn"), 1234.5)
    r.record("text", text)
    r.record("scalars", text.unicodeScalars.map { Int($0.value) })
}
