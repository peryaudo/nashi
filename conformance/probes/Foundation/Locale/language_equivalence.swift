// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_equivalence(_ r: Recorder) {
    let ids: [String] = ["en", "en-US", "en-Latn", "en-Latn-US", "en-GB", "zh-TW", "zh-Hant", "ar", "xx", ""]
    for a in ids {
        for b in ids {
            let x = Locale.Language(identifier: a)
            let y = Locale.Language(identifier: b)
            r.record("a:" + a + "|b:" + b, [x.isEquivalent(to: y), x.hasCommonParent(with: y), x == y])
        }
    }
}
