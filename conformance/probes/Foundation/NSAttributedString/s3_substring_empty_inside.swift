// SPDX-License-Identifier: Apache-2.0
// S3: attributedSubstring(from:) location 3, length 0 of "abcdef": the length.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_s3_substring_empty_inside(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef").attributedSubstring(from: rg(3, 0))
    r.record("length", s.length)
}
