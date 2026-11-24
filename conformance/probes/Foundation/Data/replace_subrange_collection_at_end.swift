// SPDX-License-Identifier: Apache-2.0
// Boundary: the empty range at endIndex appends.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_at_end(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.replaceSubrange(3..<3, with: UInt8(4)...UInt8(5))
    r.record("bytes", Array(d))
}
