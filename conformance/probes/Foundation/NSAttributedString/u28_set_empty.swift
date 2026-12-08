// SPDX-License-Identifier: Apache-2.0
// U28: setAttributedString(an empty attributed string) on "abcd" with k: the length.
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

func probe_Foundation_NSAttributedString_u28_set_empty(_ r: Recorder) {
    let m = make("abcd", [(0, 4, "k", 1)])
    m.setAttributedString(NSAttributedString(string: ""))
    r.record("length", m.length)
}
