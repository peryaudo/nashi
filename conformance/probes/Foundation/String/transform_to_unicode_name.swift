// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_to_unicode_name(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("forward", "\u{2603}a".applyingTransform(.toUnicodeName, reverse: false))
    r.record("reverse", sco("\\N{SNOWMAN}".applyingTransform(.toUnicodeName, reverse: true)))
}
