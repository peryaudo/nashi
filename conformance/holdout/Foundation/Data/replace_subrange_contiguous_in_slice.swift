// SPDX-License-Identifier: Apache-2.0
// replaceSubrange with an array on a slice: its indexes and the parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[1..<4]
    s.replaceSubrange(1..<2, with: [7, 8] as [UInt8])
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
