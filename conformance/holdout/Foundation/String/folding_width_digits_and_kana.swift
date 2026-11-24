// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_width_digits_and_kana(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("digits", sc("\u{FF10}\u{FF19}".folding(options: .widthInsensitive, locale: nil)))
    r.record("halfwidthKatakana", sc("\u{FF71}\u{FF9D}".folding(options: .widthInsensitive, locale: nil)))
}
