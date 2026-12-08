// SPDX-License-Identifier: Apache-2.0
// U31: setAttributes(nil) and setAttributes([:]) on location 0, length 2 of "abcd" with k: isEqual(to:) of the two results.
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

func probe_Foundation_NSAttributedString_u31_set_nil_isequal_empty(_ r: Recorder) {
    let a = make("abcd", [(0, 4, "k", 1)])
    let b = make("abcd", [(0, 4, "k", 1)])
    a.setAttributes(nil, range: rg(0, 2))
    b.setAttributes([:], range: rg(0, 2))
    r.record("equal", a.isEqual(to: b))
}
