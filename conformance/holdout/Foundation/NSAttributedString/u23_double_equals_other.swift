// SPDX-License-Identifier: Apache-2.0
// U23: the behavior of the public probe u23_double_equals, with other inputs.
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

func probe_Foundation_NSAttributedString_u23_double_equals_other(_ r: Recorder) {
    let a = make("pqrs", [(1, 2, "x", 4)])
    let b = make("pqrs", [(1, 2, "x", 4)])
    r.record("equal", a == b)
}
