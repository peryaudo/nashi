// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_display_name_for_key_other(_ r: Recorder) {
    let l = NSLocale(localeIdentifier: "fr_FR")
    let pairs: [(String, NSLocale.Key, Any)] = [
        ("languageCode", .languageCode, "en"), ("countryCode", .countryCode, "US"), ("identifier", .identifier, "en_US"),
        ("currencyCode", .currencyCode, "USD"), ("calendar", .calendar, Calendar(identifier: .gregorian)),
        ("scriptCode", .scriptCode, "Latn"), ("decimalSeparator", .decimalSeparator, ","),
    ]
    for (n, k, v) in pairs {
        r.record(n, l.displayName(forKey: k, value: v))
    }
}
