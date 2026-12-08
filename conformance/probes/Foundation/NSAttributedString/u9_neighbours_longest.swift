// SPDX-License-Identifier: Apache-2.0
// U9: "abcd" by addAttribute k=1 on 0..2 then 2..4: the longest effective range of attributes(at: 0) within the whole.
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

func probe_Foundation_NSAttributedString_u9_neighbours_longest(_ r: Recorder) {
    let m = make("abcd", [(0, 2, "k", 1), (2, 2, "k", 1)])
    var got = rg(-1, -1)
    _ = m.attributes(at: 0, longestEffectiveRange: &got, in: rg(0, 4))
    r.record("range", pair(got))
}
