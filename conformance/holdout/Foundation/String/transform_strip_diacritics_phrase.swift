// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_strip_diacritics_phrase(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sco("\u{15A}wi\u{119}to \u{142}\u{F3}d\u{17A}".applyingTransform(.stripDiacritics, reverse: false)))
}
