// SPDX-License-Identifier: Apache-2.0
// U41: setAttributes with Key("k") then addAttribute with Key(rawValue: "k") on "ab": attributes at 0.
import Foundation
import ProbeKit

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

func probe_Foundation_NSAttributedString_u41_attributes_one_entry(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "ab")
    m.setAttributes([NSAttributedString.Key("k"): num(1)], range: rg(0, 2))
    m.addAttribute(NSAttributedString.Key(rawValue: "k"), value: num(2), range: rg(0, 2))
    r.record("attributes", entries(m.attributes(at: 0, effectiveRange: nil)))
}
