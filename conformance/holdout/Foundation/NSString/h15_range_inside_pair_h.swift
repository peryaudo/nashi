// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h15_range_inside_pair_h(_ r: Recorder) {
    let s = "🐟🐟"
    let range: Range<String.Index>? = Range(NSRange(location: 1, length: 2), in: s)
    r.record("isNil", range == nil)
    if let range {
        r.record("bounds", [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)])
    }
}
