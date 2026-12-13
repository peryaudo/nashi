// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_identifier_separators(_ r: Recorder) {
    for s in ["zh_Hant_HK", "zh-Hant-HK", "zh_Hans_HK", "zh-Hans-HK", "zh_Hant_TW", "zh-Hant-TW", "uz_Arab_AF", "uz-Arab-AF"] {
        let n = NSLocale(localeIdentifier: s)
        r.record("i:" + s, [n.languageIdentifier, "\(n.scriptCode ?? "nil")"])
    }
}
