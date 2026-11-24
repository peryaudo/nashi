// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_diacritic_non_latin(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("cyrillic", sc("\u{419}".folding(options: .diacriticInsensitive, locale: nil)))
    r.record("hiragana", sc("\u{3069}".folding(options: .diacriticInsensitive, locale: nil)))
    r.record("greek", sc("\u{3AC}".folding(options: .diacriticInsensitive, locale: nil)))
}
