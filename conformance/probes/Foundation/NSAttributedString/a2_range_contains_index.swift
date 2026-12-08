// SPDX-License-Identifier: Apache-2.0
// A2: the effective range at index 4 of "abcdef" with k on location 0, length 2 and on location 4, length 2 contains the index.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_a2_range_contains_index(_ r: Recorder) {
    let m = make("abcdef", [(0, 2, "k", 1), (4, 2, "k", 2)])
    var got = rg(-1, -1)
    _ = m.attributes(at: 4, effectiveRange: &got)
    r.record("contains", got.location <= 4 && 4 < got.location + got.length)
}
