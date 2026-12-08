// SPDX-License-Identifier: Apache-2.0
// C6: the behavior of the public probe c6_made_up_name, with other inputs.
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

func probe_Foundation_NSAttributedString_c6_made_up_name_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "wxyz")
    m.addAttribute(key("#other.key-name"), value: num(17), range: rg(1, 2))
    r.record("value", show(m.attribute(key("#other.key-name"), at: 2, effectiveRange: nil)))
}
