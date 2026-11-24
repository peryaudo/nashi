// SPDX-License-Identifier: Apache-2.0
// Replacing everything with a collection.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_whole(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.replaceSubrange(0..<3, with: repeatElement(UInt8(5), count: 2))
    r.record("bytes", Array(d))
}
