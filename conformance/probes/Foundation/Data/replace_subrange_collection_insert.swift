// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty range inserts.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_insert(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.replaceSubrange(1..<1, with: UInt8(8)...UInt8(9))
    r.record("bytes", Array(d))
}
