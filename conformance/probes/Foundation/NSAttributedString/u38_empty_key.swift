// SPDX-License-Identifier: Apache-2.0
// U38: the empty string as a key: rawValue, and set and read back on "ab".
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// A value as text: the integer of an NSNumber, "nil" for no value, "other" for anything else.
private func show(_ v: Any?) -> String {
    guard let v else { return "nil" }
    if let n = v as? NSNumber { return "\(n.intValue)" }
    return "other"
}

func probe_Foundation_NSAttributedString_u38_empty_key(_ r: Recorder) {
    let k = NSAttributedString.Key("")
    let s = NSAttributedString(string: "ab", attributes: [k: num(3)])
    r.record("raw", k.rawValue)
    r.record("value", show(s.attribute(k, at: 0, effectiveRange: nil)))
}
