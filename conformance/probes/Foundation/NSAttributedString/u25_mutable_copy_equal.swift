// SPDX-License-Identifier: Apache-2.0
// U25: mutableCopy() of "abcd" with two stretches isEqual(to:) the receiver.
import Foundation
import ProbeKit

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

/// The mutable copy of an attributed string.
private func mcopy(_ s: NSAttributedString) -> NSMutableAttributedString {
    s.mutableCopy() as! NSMutableAttributedString
}

func probe_Foundation_NSAttributedString_u25_mutable_copy_equal(_ r: Recorder) {
    let m = make("abcd", [(0, 2, "k", 1), (2, 2, "j", 2)])
    r.record("equal", mcopy(m).isEqual(to: m))
}
