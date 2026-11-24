// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_to_latin(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("greek", sco("\u{391}\u{3B8}\u{3AE}\u{3BD}\u{3B1}".applyingTransform(.toLatin, reverse: false)))
    r.record("cyrillic", sco("\u{41C}\u{43E}\u{441}\u{43A}\u{432}\u{430}".applyingTransform(.toLatin, reverse: false)))
    r.record("katakana", sco("\u{30B9}\u{30B7}".applyingTransform(.toLatin, reverse: false)))
}
