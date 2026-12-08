// SPDX-License-Identifier: Apache-2.0
// U12: the behavior of the public probe u12_attribute_vs_attributes, with other inputs.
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

func probe_Foundation_NSAttributedString_u12_attribute_vs_attributes_other(_ r: Recorder) {
    let m = make("abcdefg", [(0, 7, "x", 3), (4, 2, "y", 4)])
    var one = rg(-1, -1)
    var all = rg(-1, -1)
    _ = m.attribute(key("x"), at: 5, longestEffectiveRange: &one, in: rg(0, 7))
    _ = m.attributes(at: 5, longestEffectiveRange: &all, in: rg(0, 7))
    r.record("attribute", pair(one))
    r.record("attributes", pair(all))
}
