// SPDX-License-Identifier: Apache-2.0
// U36: attributes(at: 1) after addAttribute between beginEditing() and endEditing(), read before endEditing().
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

/// A dictionary of attributes as "name=value" texts sorted by name.
private func entries(_ d: [NSAttributedString.Key: Any]) -> [String] {
    d.map { "\($0.key.rawValue)=\(show($0.value))" }.sorted()
}

func probe_Foundation_NSAttributedString_u36_visible_before_end(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.beginEditing()
    m.addAttribute(key("k"), value: num(1), range: rg(1, 1))
    let seen = entries(m.attributes(at: 1, effectiveRange: nil))
    m.endEditing()
    r.record("attributes", seen)
}
