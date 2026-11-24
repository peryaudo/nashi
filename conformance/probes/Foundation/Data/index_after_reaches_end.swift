// SPDX-License-Identifier: Apache-2.0
// Boundary: index(after:) of the last valid index is endIndex.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_after_reaches_end(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("isEnd", d.index(after: 2) == d.endIndex)
}
