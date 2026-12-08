// SPDX-License-Identifier: Apache-2.0
// S3: attributedSubstring(from:) location 0, length 6 of "abcdef": the string.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_s3_substring_whole_text(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef").attributedSubstring(from: rg(0, 6))
    r.record("string", s.string)
}
