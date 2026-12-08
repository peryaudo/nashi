// SPDX-License-Identifier: Apache-2.0
// U15: enumerateAttribute(k) over a plain "abc": each call's range and value.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A value as text: the integer of an NSNumber, "nil" for no value, "other" for anything else.
private func show(_ v: Any?) -> String {
    guard let v else { return "nil" }
    if let n = v as? NSNumber { return "\(n.intValue)" }
    return "other"
}

func probe_Foundation_NSAttributedString_u15_enumerate_absent_whole(_ r: Recorder) {
    let s = NSAttributedString(string: "abc")
    var calls: [String] = []
    s.enumerateAttribute(key("k"), in: rg(0, 3)) { v, range, _ in
        calls.append("\(range.location)+\(range.length):\(show(v))")
    }
    r.record("calls", calls)
}
