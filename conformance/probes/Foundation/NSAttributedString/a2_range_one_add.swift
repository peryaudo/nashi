// SPDX-License-Identifier: Apache-2.0
// A2: the effective range at index 3 of "abcdef" after one addAttribute of k on location 2, length 2.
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

func probe_Foundation_NSAttributedString_a2_range_one_add(_ r: Recorder) {
    let m = make("abcdef", [(2, 2, "k", 1)])
    var got = rg(-1, -1)
    _ = m.attributes(at: 3, effectiveRange: &got)
    r.record("range", pair(got))
}
