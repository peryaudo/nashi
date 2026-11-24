// SPDX-License-Identifier: Apache-2.0
// A longer collection makes the data longer.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_grow(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.replaceSubrange(1..<2, with: UInt8(7)...UInt8(10))
    r.record("bytes", Array(d))
}
