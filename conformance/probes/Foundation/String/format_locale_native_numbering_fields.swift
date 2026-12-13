// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_native_numbering_fields(_ r: Recorder) {
    let identifiers = [
        // Script subtag, explicit native numbering, no region override.
        "pa-Arab-PK-u-nu-native", "uz-Arab-AF-u-nu-native", "hi-Deva-IN-u-nu-native",
        "zh-Hant-TW-u-nu-native", "sr-Latn-RS-u-nu-native",
        // Latin-script language, explicit native numbering, region override.
        "en-US-u-nu-native-rg-inzzzz", "de-DE-u-nu-native-rg-chzzzz", "fr-FR-u-nu-native-rg-egzzzz",
    ]
    func scalars(_ s: String) -> [String] { s.unicodeScalars.map { String($0.value, radix: 16) } }
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        r.record(identifier + " grouping", locale.groupingSeparator.map(scalars))
        r.record(identifier + " decimal", locale.decimalSeparator.map(scalars))
        let fixed = String(format: "[%+014.2f][%14.2f][%-14.2f]", locale: locale, 1234567.25, -12.5, 3.75)
        r.record(identifier + " fixed", scalars(fixed))
        let scientific = String(format: "[%+014.3e][%14.2E][%-14.1e]", locale: locale, 1234.5, -0.000125, 98765.0)
        r.record(identifier + " scientific", scalars(scientific))
        let hex = String(format: "[%010x][%-8X][%#8x][%014.2a][%14.1A]", locale: locale,
                         48879 as Int32, 255 as Int32, 4096 as Int32, 3.5, -10.25)
        r.record(identifier + " hexadecimal", scalars(hex))
    }
}
