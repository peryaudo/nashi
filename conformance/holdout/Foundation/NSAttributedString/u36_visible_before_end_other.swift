// SPDX-License-Identifier: Apache-2.0
// U36: the behavior of the public probe u36_visible_before_end, with other inputs.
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

func probe_Foundation_NSAttributedString_u36_visible_before_end_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.beginEditing()
    m.setAttributes([key("x"): num(4)], range: rg(2, 3))
    let seen = entries(m.attributes(at: 4, effectiveRange: nil))
    m.endEditing()
    r.record("attributes", seen)
}
