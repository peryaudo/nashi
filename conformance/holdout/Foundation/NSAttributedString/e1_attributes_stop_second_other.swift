// SPDX-License-Identifier: Apache-2.0
// E1: the behavior of the public probe e1_attributes_stop_second, with other inputs.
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

func probe_Foundation_NSAttributedString_e1_attributes_stop_second_other(_ r: Recorder) {
    let m = make("abcdefgh", [(0, 2, "x", 1), (2, 2, "x", 2), (4, 2, "x", 3), (6, 2, "x", 4)])
    var n = 0
    m.enumerateAttributes(in: rg(0, 8)) { _, _, stop in
        n += 1
        if n == 3 { stop.pointee = true }
    }
    r.record("calls", n)
}
