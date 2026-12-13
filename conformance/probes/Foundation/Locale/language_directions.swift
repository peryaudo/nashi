// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_directions(_ r: Recorder) {
    let ids: [String] = ["en", "en-US", "en-Latn", "en-GB", "zh-TW", "zh-Hant", "ar", "he", "mn-Mong", "ja", "xx", "", "es-419", "sr", "pt"]
    for s in ids {
        let g = Locale.Language(identifier: s)
        r.record("i:" + s, [g.characterDirection.rawValue, g.lineLayoutDirection.rawValue])
    }
    for s in ["en", "ar", "he", "mn-Mong", "ja", "xx", ""] {
        r.record("f:" + s, [Locale.characterDirection(forLanguage: s).rawValue, Locale.lineDirection(forLanguage: s).rawValue, NSLocale.characterDirection(forLanguage: s).rawValue, NSLocale.lineDirection(forLanguage: s).rawValue])
    }
}
