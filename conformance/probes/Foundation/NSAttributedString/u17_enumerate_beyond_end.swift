// SPDX-License-Identifier: Apache-2.0
// U17: enumerateAttributes over location 0, length 7 of "abcdef" with k: the calls' ranges (may end the process).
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

func probe_Foundation_NSAttributedString_u17_enumerate_beyond_end(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef", attributes: [key("k"): num(1)])
    var ranges: [[Int]] = []
    s.enumerateAttributes(in: rg(0, 7)) { _, range, stop in
        ranges.append(pair(range))
        if ranges.count >= 8 { stop.pointee = true }
    }
    r.record("ranges", ranges)
}
