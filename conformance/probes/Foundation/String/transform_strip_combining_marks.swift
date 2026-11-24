// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_strip_combining_marks(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("decomposed", sco("e\u{301}a\u{308}".applyingTransform(.stripCombiningMarks, reverse: false)))
    r.record("precomposed", sco("\u{E9}".applyingTransform(.stripCombiningMarks, reverse: false)))
}
