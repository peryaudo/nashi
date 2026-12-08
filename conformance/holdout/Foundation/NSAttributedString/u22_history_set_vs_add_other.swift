// SPDX-License-Identifier: Apache-2.0
// U22: the behavior of the public probe u22_history_set_vs_add, with other inputs.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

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

func probe_Foundation_NSAttributedString_u22_history_set_vs_add_other(_ r: Recorder) {
    let a = NSMutableAttributedString(string: "abcdef")
    a.setAttributes([key("x"): num(5)], range: rg(0, 6))
    let b = make("abcdef", [(0, 1, "x", 5), (1, 4, "x", 5), (5, 1, "x", 5)])
    r.record("equal", a.isEqual(to: b))
}
