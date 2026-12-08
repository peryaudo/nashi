// SPDX-License-Identifier: Apache-2.0
// U36: nested beginEditing()/endEditing() pairs with a change in each level: attributes of every index at the end.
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

/// The attributes of every index in turn, each as its entries joined by ",".
private func cells(_ s: NSAttributedString) -> [String] {
    (0..<s.length).map { entries(s.attributes(at: $0, effectiveRange: nil)).joined(separator: ",") }
}

func probe_Foundation_NSAttributedString_u36_nested(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcd")
    m.beginEditing()
    m.addAttribute(key("k"), value: num(1), range: rg(0, 2))
    m.beginEditing()
    m.addAttribute(key("j"), value: num(2), range: rg(1, 2))
    m.endEditing()
    m.removeAttribute(key("k"), range: rg(0, 1))
    m.endEditing()
    r.record("cells", cells(m))
}
