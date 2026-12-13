// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_identifiers_other(_ r: Recorder) {
    let ids: [String] = ["fr", "fr-CA", "de-CH", "ko", "hi", "ru-Cyrl", "zh-Hans", "en_US_POSIX"]
    for s in ids {
        let g = Locale.Language(identifier: s)
        r.record("i:" + s, [g.maximalIdentifier, g.minimalIdentifier, "\(g.parent?.maximalIdentifier ?? "nil")", "\(g.languageCode?.identifier ?? "nil")", "\(g.script?.identifier ?? "nil")", "\(g.region?.identifier ?? "nil")"])
    }
}
