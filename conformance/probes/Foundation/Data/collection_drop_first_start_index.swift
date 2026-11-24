// SPDX-License-Identifier: Apache-2.0
// Interaction: dropFirst gives a slice that starts where the dropped bytes ended.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_drop_first_start_index(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d.dropFirst(2)
    r.record("startIndex", s.startIndex)
    r.record("bytes", Array(s))
}
