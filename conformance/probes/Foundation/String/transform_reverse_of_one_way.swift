// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_reverse_of_one_way(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("stripDiacritics", sco("cafe".applyingTransform(.stripDiacritics, reverse: true)))
    r.record("stripCombiningMarks", sco("e\u{301}".applyingTransform(.stripCombiningMarks, reverse: true)))
}
