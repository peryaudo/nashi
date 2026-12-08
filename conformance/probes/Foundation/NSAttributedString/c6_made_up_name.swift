// SPDX-License-Identifier: Apache-2.0
// C6: a name of the probe's own with spaces and punctuation, set and read back.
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

func probe_Foundation_NSAttributedString_c6_made_up_name(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.addAttribute(key("any name, at all!"), value: num(42), range: rg(0, 3))
    r.record("value", show(m.attribute(key("any name, at all!"), at: 1, effectiveRange: nil)))
}
