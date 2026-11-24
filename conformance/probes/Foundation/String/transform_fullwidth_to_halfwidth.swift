// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_fullwidth_to_halfwidth(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("forward", sco("\u{FF21}\u{FF11}\u{30AB}".applyingTransform(.fullwidthToHalfwidth, reverse: false)))
    r.record("reverse", sco("A1\u{FF76}".applyingTransform(.fullwidthToHalfwidth, reverse: true)))
}
