// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h17_range_negative_length_h(_ r: Recorder) {
    let s = "kettle"
    let range: Range<String.Index>? = Range(NSRange(location: 4, length: -2), in: s)
    r.record("isNil", range == nil)
    if let range {
        r.record("bounds", [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)])
    }
}
