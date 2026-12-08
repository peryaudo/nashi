// SPDX-License-Identifier: Apache-2.0
// L1: the behavior of the public probe l1_longest_clipped, with other inputs.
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

func probe_Foundation_NSAttributedString_l1_longest_clipped_other(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdefghij", attributes: [key("x"): num(4)])
    var got = rg(-1, -1)
    _ = s.attributes(at: 6, longestEffectiveRange: &got, in: rg(5, 4))
    r.record("range", pair(got))
}
