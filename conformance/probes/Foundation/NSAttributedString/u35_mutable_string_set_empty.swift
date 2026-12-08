// SPDX-License-Identifier: Apache-2.0
// U35: mutableString.setString("") on "abcd" with k: the length of the attributed string.
import Foundation
import ProbeKit

/// A mutable attributed string of the characters, with each stretch (location, length, name,
/// integer) added in turn by addAttribute(_:value:range:).
private func make(_ text: String, _ stretches: [(Int, Int, String, Int)]) -> NSMutableAttributedString {
    let m = NSMutableAttributedString(string: text)
    for (location, length, name, value) in stretches {
        m.addAttribute(NSAttributedString.Key(name), value: NSNumber(value: value), range: NSRange(location: location, length: length))
    }
    return m
}

func probe_Foundation_NSAttributedString_u35_mutable_string_set_empty(_ r: Recorder) {
    let m = make("abcd", [(0, 2, "k", 1), (2, 2, "j", 2)])
    m.mutableString.setString("")
    r.record("length", m.length)
}
