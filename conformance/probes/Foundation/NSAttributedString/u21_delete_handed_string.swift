// SPDX-License-Identifier: Apache-2.0
// U21: the string after enumerateAttributes whose closure deletes its handed range in the first of three stretches.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_u21_delete_handed_string(_ r: Recorder) {
    let m = make("abcdef", [(0, 2, "k", 1), (2, 2, "k", 2), (4, 2, "k", 3)])
    var n = 0
    m.enumerateAttributes(in: rg(0, 6)) { _, range, stop in
        n += 1
        if n == 1 { m.deleteCharacters(in: range) }
        if n >= 4 { stop.pointee = true }
    }
    r.record("string", m.string)
}
