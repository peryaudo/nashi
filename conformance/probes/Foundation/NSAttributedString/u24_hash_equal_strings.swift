// SPDX-License-Identifier: Apache-2.0
// U24: two attributed strings that are isEqual(to:) have equal hash (compared, not recorded).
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

func probe_Foundation_NSAttributedString_u24_hash_equal_strings(_ r: Recorder) {
    let a = make("abcd", [(0, 2, "k", 1)])
    let b = make("abcd", [(0, 2, "k", 1)])
    r.record("same", a.hash == b.hash)
}
