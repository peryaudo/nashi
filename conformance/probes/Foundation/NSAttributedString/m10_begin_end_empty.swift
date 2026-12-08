// SPDX-License-Identifier: Apache-2.0
// M10: beginEditing() then endEditing() with no change on "abc" with k: isEqual(to:) a copy taken before.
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

func probe_Foundation_NSAttributedString_m10_begin_end_empty(_ r: Recorder) {
    let m = make("abc", [(0, 3, "k", 1)])
    let before = NSAttributedString(attributedString: m)
    m.beginEditing()
    m.endEditing()
    r.record("equal", m.isEqual(to: before))
}
