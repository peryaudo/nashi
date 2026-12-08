// SPDX-License-Identifier: Apache-2.0
// U10: "abcdef" with j on 0..1 and k on 4..6: the longest effective range of attribute(k, at: 0) within the whole.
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

func probe_Foundation_NSAttributedString_u10_absent_longest_range(_ r: Recorder) {
    let m = make("abcdef", [(0, 1, "j", 1), (4, 2, "k", 2)])
    var got = rg(-1, -1)
    _ = m.attribute(key("k"), at: 0, longestEffectiveRange: &got, in: rg(0, 6))
    r.record("range", pair(got))
}
