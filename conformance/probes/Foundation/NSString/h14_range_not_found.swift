// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h14_range_not_found(_ r: Recorder) {
    let s = "abc"
    let range: Range<String.Index>? = Range(NSRange(location: NSNotFound, length: 0), in: s)
    r.record("isNil", range == nil)
    if let range {
        r.record("bounds", [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)])
    }
}
