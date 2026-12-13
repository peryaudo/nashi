// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_symbols_region_override(_ r: Recorder) {
    let identifiers = [
        "de-DE-u-rg-chzzzz", "en-US-u-rg-dezzzz", "de-CH-u-rg-frzzzz", "fr-CH-u-rg-frzzzz",
        "en-GB-u-rg-inzzzz", "it-IT-u-rg-chzzzz", "en-US-u-rg-chzzzz", "ja-JP-u-rg-frzzzz",
    ]
    for identifier in identifiers {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
