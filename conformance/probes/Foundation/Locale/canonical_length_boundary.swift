// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_length_boundary(_ r: Recorder) {
    func text(_ s: String) -> String {
        s.unicodeScalars.map { $0.escaped(asASCII: true) }.joined()
    }
    let heads = ["a", "EN_us_", "iw_IL_", "EN_us@x="]
    for (i, head) in heads.enumerated() {
        for length in [153, 154, 155, 156, 157, 158, 255, 256, 1000] {
            let s = head + String(repeating: "a", count: length - head.utf8.count)
            r.record("h\(i)-\(length)", [
                text(Locale.canonicalIdentifier(from: s)),
                text(Locale.canonicalLanguageIdentifier(from: s)),
                text(NSLocale.canonicalLocaleIdentifier(from: s)),
                text(NSLocale.canonicalLanguageIdentifier(from: s))
            ])
        }
    }
}
