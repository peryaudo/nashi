// SPDX-License-Identifier: Apache-2.0
// U6: attributedSubstring(from: whole) of "abcd" with two stretches isEqual(to:) the receiver.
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

func probe_Foundation_NSAttributedString_u6_substring_whole_isequal(_ r: Recorder) {
    let m = make("abcd", [(0, 2, "k", 1), (2, 2, "j", 2)])
    r.record("equal", m.attributedSubstring(from: rg(0, 4)).isEqual(to: m))
}
