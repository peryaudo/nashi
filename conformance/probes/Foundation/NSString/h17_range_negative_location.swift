// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h17_range_negative_location(_ r: Recorder) {
    let s = "abc"
    let range: Range<String.Index>? = Range(NSRange(location: -1, length: 1), in: s)
    r.record("isNil", range == nil)
    if let range {
        r.record("bounds", [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)])
    }
}
