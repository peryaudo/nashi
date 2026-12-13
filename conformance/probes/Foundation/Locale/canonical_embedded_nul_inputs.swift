// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_embedded_nul_inputs(_ r: Recorder) {
    func text(_ s: String) -> String {
        s.unicodeScalars.map { $0.escaped(asASCII: true) }.joined()
    }
    let inputs: [String] = ["\0", "\0EN_us", "EN_us\0", "EN_us\0FR", "iw\0_IL", "iw_IL\0", "EN_us@currency=usd\0x", "English\0"]
    for (i, s) in inputs.enumerated() {
        r.record("i\(i)", [
            text(s),
            text(Locale.canonicalIdentifier(from: s)),
            text(Locale.canonicalLanguageIdentifier(from: s)),
            text(NSLocale.canonicalLocaleIdentifier(from: s)),
            text(NSLocale.canonicalLanguageIdentifier(from: s))
        ])
    }
}
