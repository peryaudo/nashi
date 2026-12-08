// SPDX-License-Identifier: Apache-2.0
// U38: "ab" with Key("\u{00E9}")=1, read with Key("e\u{0301}").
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

func probe_Foundation_NSAttributedString_u38_normalization_as_attribute(_ r: Recorder) {
    let s = NSAttributedString(string: "ab", attributes: [NSAttributedString.Key("\u{00E9}"): num(1)])
    r.record("value", show(s.attribute(NSAttributedString.Key("e\u{0301}"), at: 0, effectiveRange: nil)))
}
