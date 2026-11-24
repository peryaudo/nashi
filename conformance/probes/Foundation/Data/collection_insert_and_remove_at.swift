// SPDX-License-Identifier: Apache-2.0
// Interaction: insert(_:at:) and remove(at:) of RangeReplaceableCollection.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_insert_and_remove_at(_ r: Recorder) {
    var d = Data([1, 2, 4])
    d.insert(3, at: 2)
    let removed = d.remove(at: 0)
    r.record("removed", removed)
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
