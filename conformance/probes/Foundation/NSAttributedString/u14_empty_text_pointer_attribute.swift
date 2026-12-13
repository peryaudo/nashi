// SPDX-License-Identifier: Apache-2.0
// U14: attribute(_:at: 0, effectiveRange:) of empty text with a non-nil pointer (may end the process).
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_u14_empty_text_pointer_attribute(_ r: Recorder) {
    let s = NSAttributedString(string: "")
    var got = rg(99, 99)
    let v = s.attribute(key("k"), at: 0, effectiveRange: &got)
    r.record("isNil", v == nil)
    r.record("range", pair(got))
}
