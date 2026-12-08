// SPDX-License-Identifier: Apache-2.0
// A5: the range of attribute(k, at: 2) of "abcdef" after one addAttribute of k on location 1, length 3.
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

func probe_Foundation_NSAttributedString_a5_range_present(_ r: Recorder) {
    let m = make("abcdef", [(1, 3, "k", 5)])
    var got = rg(-1, -1)
    _ = m.attribute(key("k"), at: 2, effectiveRange: &got)
    r.record("range", pair(got))
}
