// SPDX-License-Identifier: Apache-2.0
// U16: enumerateAttribute(k) over location 0, length 0 of an empty attributed string: the calls' ranges.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_u16_empty_string(_ r: Recorder) {
    let s = NSAttributedString(string: "")
    var ranges: [[Int]] = []
    s.enumerateAttribute(key("k"), in: rg(0, 0)) { _, range, _ in ranges.append(pair(range)) }
    r.record("ranges", ranges)
}
