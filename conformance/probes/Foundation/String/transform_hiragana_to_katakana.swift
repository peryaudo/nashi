// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_hiragana_to_katakana(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("forward", sco("\u{3072}\u{3089}\u{304C}\u{306A}".applyingTransform(.hiraganaToKatakana, reverse: false)))
    r.record("reverse", sco("\u{30AB}\u{30BF}\u{30AB}\u{30CA}".applyingTransform(.hiraganaToKatakana, reverse: true)))
}
