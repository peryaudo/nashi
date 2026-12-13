// SPDX-License-Identifier: Apache-2.0
// U29: m.insert(m, at: 2) for "abc" with k, j, i on indexes 0, 1, 2: string and the attribute names of every index.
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

func probe_Foundation_NSAttributedString_u29_insert_self_three_runs(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abc")
    m.addAttribute(key("k"), value: num(1), range: rg(0, 1))
    m.addAttribute(key("j"), value: num(2), range: rg(1, 1))
    m.addAttribute(key("i"), value: num(3), range: rg(2, 1))
    m.insert(m, at: 2)
    r.record("string", m.string)
    r.record("cells", (0..<m.length).map { m.attributes(at: $0, effectiveRange: nil).keys.map { $0.rawValue }.sorted().joined(separator: ",") })
}
