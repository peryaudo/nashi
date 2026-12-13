// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_identifiers(_ r: Recorder) {
    let ids: [String] = ["en", "en-US", "en-Latn", "en-GB", "zh-TW", "zh-Hant", "ar", "he", "mn-Mong", "ja", "xx", "", "es-419", "sr", "pt"]
    for s in ids {
        let g = Locale.Language(identifier: s)
        r.record("i:" + s, [g.maximalIdentifier, g.minimalIdentifier, "\(g.parent?.maximalIdentifier ?? "nil")", "\(g.languageCode?.identifier ?? "nil")", "\(g.script?.identifier ?? "nil")", "\(g.region?.identifier ?? "nil")"])
    }
}
