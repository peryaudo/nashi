// SPDX-License-Identifier: Apache-2.0
// replaceSubrange(_:with:) with a collection that has no contiguous storage.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_basic(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.replaceSubrange(1..<3, with: UInt8(20)...UInt8(21))
    r.record("bytes", Array(d))
}
