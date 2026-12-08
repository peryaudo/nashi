// SPDX-License-Identifier: Apache-2.0
// C3: init(attributedString:) of "abcd" with two stretches: isEqual(to:) the source.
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

func probe_Foundation_NSAttributedString_c3_init_attributed_isequal(_ r: Recorder) {
    let source = make("abcd", [(0, 2, "k", 1), (2, 2, "j", 2)])
    let s = NSAttributedString(attributedString: source)
    r.record("equal", s.isEqual(to: source))
}
