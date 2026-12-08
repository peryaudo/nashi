// SPDX-License-Identifier: Apache-2.0
// U33: addAttribute(k, value: 2, range: location 1, length 2) on "abcd" with k=1 and j=3 on the whole: the value of j at every index.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A value as text: the integer of an NSNumber, "nil" for no value, "other" for anything else.
private func show(_ v: Any?) -> String {
    guard let v else { return "nil" }
    if let n = v as? NSNumber { return "\(n.intValue)" }
    return "other"
}

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_u33_add_keeps_other(_ r: Recorder) {
    let m = make("abcd", [(0, 4, "k", 1), (0, 4, "j", 3)])
    m.addAttribute(key("k"), value: num(2), range: rg(1, 2))
    r.record("values", (0..<4).map { show(m.attribute(key("j"), at: $0, effectiveRange: nil)) })
}
