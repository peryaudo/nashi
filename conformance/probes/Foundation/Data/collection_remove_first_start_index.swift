// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the first index after removeFirst(), since a Data is its own slice type.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_remove_first_start_index(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let removed = d.removeFirst()
    r.record("removed", removed)
    r.record("startIndex", d.startIndex)
    r.record("endIndex", d.endIndex)
    r.record("bytes", Array(d))
}
