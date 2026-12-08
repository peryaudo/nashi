// SPDX-License-Identifier: Apache-2.0
// A6: the behavior of the public probe a6_walk_effective, with other inputs.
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

func probe_Foundation_NSAttributedString_a6_walk_effective_other(_ r: Recorder) {
    let m = make("abcdefghij", [(1, 3, "x", 1), (4, 1, "x", 2), (7, 2, "y", 3)])
    var i = 0
    var covered = 0
    var steps = 0
    while i < m.length && steps < 16 {
        var got = rg(0, 0)
        _ = m.attribute(key("x"), at: i, effectiveRange: &got)
        covered += got.location + got.length - i
        i = got.location + got.length
        steps += 1
    }
    r.record("covered", covered)
}
