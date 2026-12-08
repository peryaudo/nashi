// SPDX-License-Identifier: Apache-2.0
// X3: attributedSubstring(from: location 7, length 0) of "abcdef": the length (may end the process).
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_x3_substring_beyond_empty(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef").attributedSubstring(from: rg(7, 0))
    r.record("length", s.length)
}
