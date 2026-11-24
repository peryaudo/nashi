// SPDX-License-Identifier: Apache-2.0
// The indexes of a slice after a replacement that makes it shorter.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_in_slice_shrink(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[1..<6]
    s.replaceSubrange(2..<5, with: CollectionOfOne<UInt8>(0))
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("slice", Array(s))
}
