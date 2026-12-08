// SPDX-License-Identifier: Apache-2.0
// U34: "abcd" with k on the whole and j on 2..4, then removeAttribute(j, whole): the longest effective range at 0.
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

func probe_Foundation_NSAttributedString_u34_remove_joins_longest(_ r: Recorder) {
    let m = make("abcd", [(0, 4, "k", 1), (2, 2, "j", 2)])
    m.removeAttribute(key("j"), range: rg(0, 4))
    var got = rg(-1, -1)
    _ = m.attributes(at: 0, longestEffectiveRange: &got, in: rg(0, 4))
    r.record("range", pair(got))
}
