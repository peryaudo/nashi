// SPDX-License-Identifier: Apache-2.0
// L2: attribute(k, at: 2, longestEffectiveRange:in: location 2, length 1) of "abcdef" with k on location 1, length 3.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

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

func probe_Foundation_NSAttributedString_l2_attribute_longest_clipped(_ r: Recorder) {
    let m = make("abcdef", [(1, 3, "k", 5)])
    var got = rg(-1, -1)
    _ = m.attribute(key("k"), at: 2, longestEffectiveRange: &got, in: rg(2, 1))
    r.record("range", pair(got))
}
