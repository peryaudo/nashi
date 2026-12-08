// SPDX-License-Identifier: Apache-2.0
// U11: the behavior of the public probe u11_equal_mutable_strings, with other inputs.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_u11_equal_mutable_strings_other(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.addAttribute(key("x"), value: NSMutableString(string: "same"), range: rg(0, 3))
    m.addAttribute(key("x"), value: NSMutableString(string: "same"), range: rg(3, 3))
    var got = rg(-1, -1)
    _ = m.attribute(key("x"), at: 4, longestEffectiveRange: &got, in: rg(0, 6))
    r.record("range", pair(got))
}
