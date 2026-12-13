// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_identifier_scripts(_ r: Recorder) {
    for s in ["zh_Hans_HK", "sr_Latn_RS", "uz_Arab_AF", "zh_Hant", "en_Latn_US", "en_US_POSIX"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.languageIdentifier, n.languageCode, "\(n.scriptCode ?? "nil")", "\(n.regionCode ?? "nil")"])
    }
}
