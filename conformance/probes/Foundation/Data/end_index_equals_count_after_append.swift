// SPDX-License-Identifier: Apache-2.0
// Interaction: endIndex follows count as bytes are appended.
import Foundation
import ProbeKit

func probe_Foundation_Data_end_index_equals_count_after_append(_ r: Recorder) {
    var d = Data([1, 2])
    d.append(Data([3, 4, 5]))
    r.record("endIndex", d.endIndex)
    r.record("count", d.count)
}
