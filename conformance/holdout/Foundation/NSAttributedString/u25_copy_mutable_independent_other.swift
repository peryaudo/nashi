// SPDX-License-Identifier: Apache-2.0
// U25: the behavior of the public probe u25_copy_mutable_independent, with other inputs.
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

func probe_Foundation_NSAttributedString_u25_copy_mutable_independent_other(_ r: Recorder) {
    let m = make("pqrst", [(1, 2, "x", 1)])
    let c = m.copy() as! NSAttributedString
    m.deleteCharacters(in: rg(0, 4))
    r.record("string", c.string)
}
