// SPDX-License-Identifier: Apache-2.0
// Interaction: removeSubrange of RangeReplaceableCollection.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_remove_subrange(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.removeSubrange(1..<4)
    r.record("bytes", Array(d))
}
