// SPDX-License-Identifier: Apache-2.0
// U19: enumerateAttributes with .longestEffectiveRangeNotRequired over "abcd" made by addAttribute k=1 on 0..2 then 2..4: the calls' ranges.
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

func probe_Foundation_NSAttributedString_u19_not_required_attributes(_ r: Recorder) {
    let m = make("abcd", [(0, 2, "k", 1), (2, 2, "k", 1)])
    var ranges: [[Int]] = []
    m.enumerateAttributes(in: rg(0, 4), options: .longestEffectiveRangeNotRequired) { _, range, _ in ranges.append(pair(range)) }
    r.record("ranges", ranges)
}
