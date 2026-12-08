// SPDX-License-Identifier: Apache-2.0
// S1: string after replaceCharacters of location 1, length 2 of "abcd" with "XYZ".
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_s1_string_after_change(_ r: Recorder) {
    let m = NSMutableAttributedString(string: "abcd")
    m.replaceCharacters(in: rg(1, 2), with: "XYZ")
    r.record("string", m.string)
}
