// SPDX-License-Identifier: Apache-2.0
// S1: string of "abcd" with two stretches: the characters alone.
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

func probe_Foundation_NSAttributedString_s1_string_ignores_attributes(_ r: Recorder) {
    let m = make("abcd", [(0, 2, "k", 1), (1, 3, "j", 2)])
    r.record("string", m.string)
}
