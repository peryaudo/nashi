// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_width_fullwidth_digits(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("digits", sc("\u{FF11}\u{FF12}\u{FF13}".folding(options: .widthInsensitive, locale: nil)))
    r.record("latin", sc("\u{FF21}\u{FF42}".folding(options: .widthInsensitive, locale: nil)))
    r.record("halfwidthKana", sc("\u{FF76}\u{FF85}".folding(options: .widthInsensitive, locale: nil)))
    r.record("ideographicSpace", sc("\u{3000}".folding(options: .widthInsensitive, locale: nil)))
}
