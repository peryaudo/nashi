// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h15_range_starts_inside_pair(_ r: Recorder) {
    let s = "a😀b"
    let range: Range<String.Index>? = Range(NSRange(location: 2, length: 2), in: s)
    r.record("isNil", range == nil)
    if let range {
        r.record("bounds", [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)])
    }
}
