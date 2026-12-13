// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_long_language_codes(_ r: Recorder) {
    let ids = ["abcd", "qaaa", "qaab", "zzzz", "abcde", "abcdefgh", "engl", "enus", "english", "English",
               "welsh", "burmese", "abcd_Latn", "qaaa_Shaw", "abcd_POSIX", "abcd_US", "abcd_GB",
               "qaaa_LR", "abcd@rg=gbzzzz", "qaaa@ms=ussystem", "abcd@measure=uksystem"]
    for s in ids {
        let own = NSLocale(localeIdentifier: s)
        let bridged = Locale(identifier: s) as NSLocale
        r.record("i:" + s, [own, bridged].map { ($0.object(forKey: .measurementSystem) as? String) ?? "none" })
    }
}
