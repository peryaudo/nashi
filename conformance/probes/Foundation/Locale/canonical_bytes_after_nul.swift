// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_bytes_after_nul(_ r: Recorder) {
    func text(_ s: String) -> String {
        s.unicodeScalars.map { $0.escaped(asASCII: true) }.joined()
    }
    let inputs: [String] = [
        "EN_us\0\u{E9}",
        "EN_us\0FR\u{80}",
        "iw_IL\0\u{65E5}\u{672C}",
        "EN_us@currency=usd\0\u{E9}",
        "English\0\u{FF21}",
        "EN_us\0\u{E9}\0x",
        "EN_us\0\0\u{E9}",
        "\0\u{E9}",
        "EN_us\u{E9}\0",
        "EN_us\0\u{7F}",
        "EN_us\0" + String(repeating: "a", count: 1000)
    ]
    for (i, s) in inputs.enumerated() {
        r.record("i\(i)", [
            text(String(s.prefix(40))),
            text(Locale.canonicalIdentifier(from: s)),
            text(Locale.canonicalLanguageIdentifier(from: s)),
            text(NSLocale.canonicalLocaleIdentifier(from: s)),
            text(NSLocale.canonicalLanguageIdentifier(from: s))
        ])
    }
}
