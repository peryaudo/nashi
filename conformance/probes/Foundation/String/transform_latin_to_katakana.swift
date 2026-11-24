// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_latin_to_katakana(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("forward", sco("sushi".applyingTransform(.latinToKatakana, reverse: false)))
    r.record("reverse", sco("\u{30B9}\u{30B7}".applyingTransform(.latinToKatakana, reverse: true)))
}
