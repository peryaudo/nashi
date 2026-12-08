// SPDX-License-Identifier: Apache-2.0
// X2: attributes(at: 5, longestEffectiveRange:in: 0,6) of "abcdef" with k=1 on the whole: the range (the bound short of index 6, which ended the process).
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

func probe_Foundation_NSAttributedString_x2_index5_limit_whole(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): num(1)])
    var got = rg(-1, -1)
    _ = s.attributes(at: 5, longestEffectiveRange: &got, in: rg(0, 6))
    r.record("range", pair(got))
}
