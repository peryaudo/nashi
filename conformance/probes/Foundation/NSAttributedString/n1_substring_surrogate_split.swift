// SPDX-License-Identifier: Apache-2.0
// Substring of one unit of a surrogate pair: length and the unit.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n1_substring_surrogate_split(_ r: Recorder) {
    let s = NSAttributedString(string: "\u{1F600}", attributes: [key("k"): 1])
    let sub = s.attributedSubstring(from: rg(0, 1))
    r.record("length", sub.length)
    r.record("unit", sub.string.utf16.first.map { Int($0) })
}
