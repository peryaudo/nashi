// SPDX-License-Identifier: Apache-2.0
// U22: isEqual(to:) of "abcd" by one setAttributes([k: 1]) on the whole against two addAttribute k=1 on the halves.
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

func probe_Foundation_NSAttributedString_u22_history_set_vs_add(_ r: Recorder) {
    let a = NSMutableAttributedString(string: "abcd")
    a.setAttributes([key("k"): num(1)], range: rg(0, 4))
    let b = make("abcd", [(0, 2, "k", 1), (2, 2, "k", 1)])
    r.record("equal", a.isEqual(to: b))
}
