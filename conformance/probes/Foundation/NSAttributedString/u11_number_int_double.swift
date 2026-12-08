// SPDX-License-Identifier: Apache-2.0
// U11: k holding NSNumber(value: 1) on 0..2 and NSNumber(value: 1.0) on 2..4: the longest effective range of k at 0.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_u11_number_int_double(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcd")
    m.addAttribute(key("k"), value: NSNumber(value: 1), range: rg(0, 2))
    m.addAttribute(key("k"), value: NSNumber(value: 1.0), range: rg(2, 2))
    var got = rg(-1, -1)
    _ = m.attribute(key("k"), at: 0, longestEffectiveRange: &got, in: rg(0, 4))
    r.record("range", pair(got))
}
