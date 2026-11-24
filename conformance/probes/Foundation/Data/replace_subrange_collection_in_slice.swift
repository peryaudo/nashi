// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the indexes of a slice after a replacement that changes its length.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[2..<5]
    s.replaceSubrange(3..<4, with: UInt8(7)...UInt8(9))
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
