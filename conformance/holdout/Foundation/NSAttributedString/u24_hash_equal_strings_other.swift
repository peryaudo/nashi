// SPDX-License-Identifier: Apache-2.0
// U24: the behavior of the public probe u24_hash_equal_strings, with other inputs.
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

func probe_Foundation_NSAttributedString_u24_hash_equal_strings_other(_ r: Recorder) {
    let a = make("pqrstu", [(1, 4, "x", 2), (3, 2, "y", 3)])
    let b = make("pqrstu", [(1, 4, "x", 2), (3, 2, "y", 3)])
    r.record("same", a.hash == b.hash)
}
