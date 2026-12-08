// SPDX-License-Identifier: Apache-2.0
// E3/U19: the behavior of the public probe e3_default_joins_attributes, with other inputs.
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

func probe_Foundation_NSAttributedString_e3_default_joins_attributes_other(_ r: Recorder) {
    let m = make("abcdef", [(0, 1, "x", 3), (1, 2, "x", 3), (3, 3, "x", 3)])
    var ranges: [[Int]] = []
    m.enumerateAttributes(in: rg(0, 6)) { _, range, _ in ranges.append(pair(range)) }
    r.record("ranges", ranges)
}
