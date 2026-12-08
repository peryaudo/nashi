// SPDX-License-Identifier: Apache-2.0
// E2: enumerateAttribute(k) over init(string:attributes:) of "abcdef" with k=4: each call's range and value.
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

func probe_Foundation_NSAttributedString_e2_attribute_whole_one_value(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): num(4)])
    var calls: [String] = []
    s.enumerateAttribute(key("k"), in: rg(0, 6)) { v, range, _ in
        calls.append("\(range.location)+\(range.length):\(show(v))")
    }
    r.record("calls", calls)
}
