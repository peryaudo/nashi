// SPDX-License-Identifier: Apache-2.0
// U14: the range of attribute(j, at: 1) of init(string:attributes:) of "abc" with k=1, which answers nil: whether it is filled, and what with.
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

func probe_Foundation_NSAttributedString_u14_range_for_nil_value(_ r: Recorder) {
    let s = NSAttributedString(string: "abc", attributes: [key("k"): num(1)])
    var got = rg(99, 99)
    _ = s.attribute(key("j"), at: 1, effectiveRange: &got)
    r.record("range", pair(got))
}
