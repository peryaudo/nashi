// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty collection removes the range.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_empty_replacement(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.replaceSubrange(1..<3, with: EmptyCollection<UInt8>())
    r.record("bytes", Array(d))
}
