// SPDX-License-Identifier: Apache-2.0
// L1: attributes(at: 1, longestEffectiveRange:in: whole) of "abcdef" with k on the whole and j on location 3, length 3.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_l1_longest_bounded_by_other(_ r: Recorder) {
    let m = make("abcdef", [(0, 6, "k", 1), (3, 3, "j", 2)])
    var got = rg(-1, -1)
    _ = m.attributes(at: 1, longestEffectiveRange: &got, in: rg(0, 6))
    r.record("range", pair(got))
}
