// SPDX-License-Identifier: Apache-2.0
// U13: attribute(_:at: 0, longestEffectiveRange:in: location 4, length 2) with k on (0, 2) and j on (2, 4): the range (may end the process).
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

func probe_Foundation_NSAttributedString_u13_limit_beyond_short_run_attribute(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcdef")
    m.addAttribute(key("k"), value: num(1), range: rg(0, 2))
    m.addAttribute(key("j"), value: num(2), range: rg(2, 4))
    var got = rg(-1, -1)
    _ = m.attribute(key("k"), at: 0, longestEffectiveRange: &got, in: rg(4, 2))
    r.record("range", pair(got))
}
