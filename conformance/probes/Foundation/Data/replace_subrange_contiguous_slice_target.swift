// SPDX-License-Identifier: Apache-2.0
// replaceSubrange with an array on a slice: its indexes and the parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_slice_target(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[3...]
    s.replaceSubrange(4..<6, with: [9] as [UInt8])
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
