// SPDX-License-Identifier: Apache-2.0
// U26: description of "ab" with keys z, a, m set in that order (the order of more than two keys).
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

func probe_Foundation_NSAttributedString_u26_description_three_keys(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "ab")
    m.addAttribute(key("z"), value: "1", range: rg(0, 2))
    m.addAttribute(key("a"), value: "2", range: rg(0, 2))
    m.addAttribute(key("m"), value: "3", range: rg(0, 2))
    r.record("text", m.description)
}
