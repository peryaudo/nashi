// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of "abcd" with k against the same with j added on index 3.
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

func probe_Foundation_NSAttributedString_q1_extra_name(_ r: Recorder) {
    let a = make("abcd", [(0, 4, "k", 1)])
    let b = make("abcd", [(0, 4, "k", 1), (3, 1, "j", 1)])
    r.record("equal", a.isEqual(to: b))
}
