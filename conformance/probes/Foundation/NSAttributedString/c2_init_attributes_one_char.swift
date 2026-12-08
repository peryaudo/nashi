// SPDX-License-Identifier: Apache-2.0
// C2: init(string:attributes:) of "a" with k=1: the attributes of index 0.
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

func probe_Foundation_NSAttributedString_c2_init_attributes_one_char(_ r: Recorder) {
    let s = NSAttributedString(string: "a", attributes: [key("k"): num(1)])
    r.record("attributes", entries(s.attributes(at: 0, effectiveRange: nil)))
}
