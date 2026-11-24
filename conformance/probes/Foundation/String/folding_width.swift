// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_width(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("fullwidthLatin", sc("\u{FF21}\u{FF42}\u{FF11}".folding(options: .widthInsensitive, locale: nil)))
    r.record("halfwidthKatakana", sc("\u{FF76}".folding(options: .widthInsensitive, locale: nil)))
    r.record("ideographicSpace", sc("\u{3000}".folding(options: .widthInsensitive, locale: nil)))
}
