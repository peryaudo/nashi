// SPDX-License-Identifier: Apache-2.0
// U28: append(an empty attributed string) to "ab" with k: isEqual(to:) a copy taken before.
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

func probe_Foundation_NSAttributedString_u28_append_empty(_ r: Recorder) {
    let m = make("ab", [(0, 2, "k", 1)])
    let before = NSAttributedString(attributedString: m)
    m.append(NSAttributedString(string: ""))
    r.record("equal", m.isEqual(to: before))
}
