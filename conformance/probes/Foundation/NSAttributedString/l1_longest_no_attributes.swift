// SPDX-License-Identifier: Apache-2.0
// L1: attributes(at: 4, longestEffectiveRange:in: whole) of a plain "abcdef".
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_l1_longest_no_attributes(_ r: Recorder) {
    let s = NSAttributedString(string: "abcdef")
    var got = rg(-1, -1)
    _ = s.attributes(at: 4, longestEffectiveRange: &got, in: rg(0, 6))
    r.record("range", pair(got))
}
