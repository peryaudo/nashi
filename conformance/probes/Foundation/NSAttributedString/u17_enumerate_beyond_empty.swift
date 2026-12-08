// SPDX-License-Identifier: Apache-2.0
// U17: enumerateAttribute(k) over location 7, length 0 of "abcdef": the calls' ranges (may end the process).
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

func probe_Foundation_NSAttributedString_u17_enumerate_beyond_empty(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): num(1)])
    var ranges: [[Int]] = []
    s.enumerateAttribute(key("k"), in: rg(7, 0)) { _, range, _ in ranges.append(pair(range)) }
    r.record("ranges", ranges)
}
