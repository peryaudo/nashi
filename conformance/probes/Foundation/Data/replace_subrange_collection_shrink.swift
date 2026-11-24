// SPDX-License-Identifier: Apache-2.0
// A shorter collection makes the data shorter.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_collection_shrink(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.replaceSubrange(1..<4, with: CollectionOfOne<UInt8>(9))
    r.record("bytes", Array(d))
}
