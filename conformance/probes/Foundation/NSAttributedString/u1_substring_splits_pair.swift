// SPDX-License-Identifier: Apache-2.0
// U1: attributedSubstring(from: location 1, length 1) of "a\u{1F600}b": length and UTF-16 count of its string.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_u1_substring_splits_pair(_ r: Recorder) {
    let s = NSAttributedString(string: "a\u{1F600}b").attributedSubstring(from: rg(1, 1))
    r.record("length", s.length)
    r.record("utf16", s.string.utf16.count)
}
