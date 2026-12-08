// SPDX-License-Identifier: Apache-2.0
// U21: the behavior of the public probe u21_delete_handed_range, with other inputs.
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

func probe_Foundation_NSAttributedString_u21_delete_handed_range_other(_ r: Recorder) {
    let m = make("abcdefgh", [(0, 3, "x", 1), (3, 3, "x", 2), (6, 2, "x", 3)])
    var ranges: [[Int]] = []
    m.enumerateAttributes(in: rg(0, 8)) { _, range, stop in
        ranges.append(pair(range))
        if ranges.count == 1 { m.deleteCharacters(in: range) }
        if ranges.count >= 4 { stop.pointee = true }
    }
    r.record("ranges", ranges)
}
