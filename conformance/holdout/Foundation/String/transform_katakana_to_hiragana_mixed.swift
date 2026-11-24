// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_katakana_to_hiragana_mixed(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sco("\u{30A2}a\u{3042}\u{30FC}".applyingTransform(.hiraganaToKatakana, reverse: true)))
}
