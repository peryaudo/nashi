// SPDX-License-Identifier: Apache-2.0
// U21: enumerateAttributes over three stretches of "abcdef" whose closure replaces its handed range with "WXYZ" in the first call: the handed ranges.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_u21_replace_longer(_ r: Recorder) {
    let m = make("abcdef", [(0, 2, "k", 1), (2, 2, "k", 2), (4, 2, "k", 3)])
    var ranges: [[Int]] = []
    m.enumerateAttributes(in: rg(0, 6)) { _, range, stop in
        ranges.append(pair(range))
        if ranges.count == 1 { m.replaceCharacters(in: range, with: "WXYZ") }
        if ranges.count >= 4 { stop.pointee = true }
    }
    r.record("ranges", ranges)
}
