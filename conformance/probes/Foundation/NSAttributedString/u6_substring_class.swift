// SPDX-License-Identifier: Apache-2.0
// U6: attributedSubstring(from:) of a mutable receiver is an NSMutableAttributedString or not.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_u6_substring_class(_ r: Recorder) {
    let m = make("abcdef", [(1, 2, "k", 1)])
    let s: AnyObject = m.attributedSubstring(from: rg(1, 3))
    r.record("mutable", s is NSMutableAttributedString)
}
