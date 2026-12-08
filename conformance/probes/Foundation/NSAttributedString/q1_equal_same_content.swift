// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of two strings built alike ("abcd", k on 0..2, j on 2..4).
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

func probe_Foundation_NSAttributedString_q1_equal_same_content(_ r: Recorder) {
    let a = make("abcd", [(0, 2, "k", 1), (2, 2, "j", 2)])
    let b = make("abcd", [(0, 2, "k", 1), (2, 2, "j", 2)])
    r.record("equal", a.isEqual(to: b))
}
