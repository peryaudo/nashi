// SPDX-License-Identifier: Apache-2.0
// L4: walking "abcdef" (k=1 on 0..2 and 2..4, j=1 on 4..6) by attributes(at:longestEffectiveRange:in:) with the rest of the string as limit: the ranges.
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

func probe_Foundation_NSAttributedString_l4_walk_longest(_ r: Recorder) {
    let m = make("abcdef", [(0, 2, "k", 1), (2, 2, "k", 1), (4, 2, "j", 1)])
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
