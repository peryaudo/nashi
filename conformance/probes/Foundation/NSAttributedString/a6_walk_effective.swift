// SPDX-License-Identifier: Apache-2.0
// A6: walking "abcdef" (k=1 on 0..2, k=2 on 2..4) by attribute(k, at:effectiveRange:) from the end of each range: the characters covered in total.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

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

func probe_Foundation_NSAttributedString_a6_walk_effective(_ r: Recorder) {
    let m = make("abcdef", [(0, 2, "k", 1), (2, 2, "k", 2)])
    var i = 0
    var covered = 0
    var steps = 0
    while i < m.length && steps < 16 {
        var got = rg(0, 0)
        _ = m.attribute(key("k"), at: i, effectiveRange: &got)
        covered += got.location + got.length - i
        i = got.location + got.length
        steps += 1
    }
    r.record("covered", covered)
}
