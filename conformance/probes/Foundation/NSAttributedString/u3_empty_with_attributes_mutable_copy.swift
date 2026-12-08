// SPDX-License-Identifier: Apache-2.0
// U3: mutableCopy() of NSAttributedString(string: "", attributes: [k: 1]) then replaceCharacters(in: location 0, length 0, with: "x"): attributes of every index.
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

/// The mutable copy of an attributed string.
private func mcopy(_ s: NSAttributedString) -> NSMutableAttributedString {
    s.mutableCopy() as! NSMutableAttributedString
}

func probe_Foundation_NSAttributedString_u3_empty_with_attributes_mutable_copy(_ r: Recorder) {
    let m = mcopy(NSAttributedString(string: "", attributes: [key("k"): num(1)]))
    m.replaceCharacters(in: rg(0, 0), with: "x")
    r.record("cells", cells(m))
}
