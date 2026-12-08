// SPDX-License-Identifier: Apache-2.0
// U8: the behavior of the public probe u8_plain_effective_range, with other inputs.
import Foundation
import ProbeKit

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

/// A range as [location, length].
private func pair(_ range: NSRange) -> [Int] { [range.location, range.length] }

func probe_Foundation_NSAttributedString_u8_plain_effective_range_other(_ r: Recorder) {
    let s = NSMutableAttributedString(string: "abcdefghi")
    var got = rg(-1, -1)
    _ = s.attributes(at: 7, effectiveRange: &got)
    r.record("range", pair(got))
}
