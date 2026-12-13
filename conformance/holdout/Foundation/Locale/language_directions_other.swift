// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_directions_other(_ r: Recorder) {
    let ids: [String] = ["fa", "ur", "zh-Hant", "ko", "ug", "th"]
    for s in ids {
        let g = Locale.Language(identifier: s)
        r.record("i:" + s, [g.characterDirection.rawValue, g.lineLayoutDirection.rawValue])
        r.record("f:" + s, [Locale.characterDirection(forLanguage: s).rawValue, Locale.lineDirection(forLanguage: s).rawValue])
    }
}
