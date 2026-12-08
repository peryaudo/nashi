// SPDX-License-Identifier: Apache-2.0
// M6: deleteCharacters(in: whole) on "abc" with k: length afterwards.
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

func probe_Foundation_NSAttributedString_m6_delete_all(_ r: Recorder) {
    let m = make("abc", [(0, 3, "k", 1)])
    m.deleteCharacters(in: rg(0, 3))
    r.record("length", m.length)
}
