// SPDX-License-Identifier: Apache-2.0
// U20: the behavior of the public probe u20_cut_attributes, with other inputs.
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

func probe_Foundation_NSAttributedString_u20_cut_attributes_other(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdefghij", attributes: [key("x"): num(3)])
    var ranges: [[Int]] = []
    s.enumerateAttributes(in: rg(3, 5)) { _, range, _ in ranges.append(pair(range)) }
    r.record("ranges", ranges)
}
