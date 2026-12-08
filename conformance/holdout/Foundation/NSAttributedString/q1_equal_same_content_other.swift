// SPDX-License-Identifier: Apache-2.0
// Q1: the behavior of the public probe q1_equal_same_content, with other inputs.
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

func probe_Foundation_NSAttributedString_q1_equal_same_content_other(_ r: Recorder) {
    let a = make("pqrstu", [(1, 3, "x", 6), (3, 3, "y", 7)])
    let b = make("pqrstu", [(1, 3, "x", 6), (3, 3, "y", 7)])
    r.record("equal", a.isEqual(to: b))
}
