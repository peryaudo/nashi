// SPDX-License-Identifier: Apache-2.0
// U13: attributes(at: 2, longestEffectiveRange:in: location 2, length 0) of "abcdef" with k on the whole: the range (may end the process).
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

func probe_Foundation_NSAttributedString_u13_limit_empty_at_index(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): num(1)])
    var got = rg(-1, -1)
    _ = s.attributes(at: 2, longestEffectiveRange: &got, in: rg(2, 0))
    r.record("range", pair(got))
}
