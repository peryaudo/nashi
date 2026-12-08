// SPDX-License-Identifier: Apache-2.0
// M9: the behavior of the public probe m9_mutable_string_append, with other inputs.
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

func probe_Foundation_NSAttributedString_m9_mutable_string_append_other(_ r: Recorder) {
    let m = make("pq", [(0, 2, "x", 1)])
    m.mutableString.append("rstu")
    r.record("string", m.string)
    r.record("length", m.length)
}
