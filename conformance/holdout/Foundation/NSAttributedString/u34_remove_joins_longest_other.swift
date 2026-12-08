// SPDX-License-Identifier: Apache-2.0
// U34: the behavior of the public probe u34_remove_joins_longest, with other inputs.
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

func probe_Foundation_NSAttributedString_u34_remove_joins_longest_other(_ r: Recorder) {
    let m = make("abcdef", [(0, 6, "x", 1), (1, 2, "y", 2), (4, 1, "y", 3)])
    m.removeAttribute(key("y"), range: rg(0, 6))
    var got = rg(-1, -1)
    _ = m.attributes(at: 3, longestEffectiveRange: &got, in: rg(0, 6))
    r.record("range", pair(got))
}
