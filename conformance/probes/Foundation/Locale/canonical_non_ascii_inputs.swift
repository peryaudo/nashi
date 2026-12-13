// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_non_ascii_inputs(_ r: Recorder) {
    func text(_ s: String) -> String {
        s.unicodeScalars.map { $0.escaped(asASCII: true) }.joined()
    }
    let inputs: [String] = ["\u{E9}", "EN_us_\u{E9}", "EN_us@currency=\u{E9}", "iw_\u{E9}", "\u{E9}_US", "Fran\u{E7}ais", "\u{65E5}\u{672C}\u{8A9E}", "EN_us_\u{FF21}", "EN_us_E\u{301}", "EN_us_\u{7F}", "EN_us_\u{80}"]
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
