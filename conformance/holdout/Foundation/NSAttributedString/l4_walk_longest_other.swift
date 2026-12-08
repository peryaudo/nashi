// SPDX-License-Identifier: Apache-2.0
// L4: the behavior of the public probe l4_walk_longest, with other inputs.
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

func probe_Foundation_NSAttributedString_l4_walk_longest_other(_ r: Recorder) {
    let m = make("abcdefgh", [(0, 3, "x", 2), (3, 2, "x", 2), (5, 1, "y", 1), (6, 2, "y", 1)])
    var ranges: [[Int]] = []
    var i = 0
    while i < m.length && ranges.count < 16 {
        var got = rg(0, 0)
        _ = m.attributes(at: i, longestEffectiveRange: &got, in: rg(i, m.length - i))
        ranges.append(pair(got))
        i = got.location + got.length
    }
    r.record("ranges", ranges)
}
