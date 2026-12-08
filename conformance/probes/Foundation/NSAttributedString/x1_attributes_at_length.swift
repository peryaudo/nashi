// SPDX-License-Identifier: Apache-2.0
// X1: attributes(at: 6) of "abcdef" with k (index equal to the length): the attributes (may end the process).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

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

func probe_Foundation_NSAttributedString_x1_attributes_at_length(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): num(1)])
    r.record("attributes", entries(s.attributes(at: 6, effectiveRange: nil)))
}
