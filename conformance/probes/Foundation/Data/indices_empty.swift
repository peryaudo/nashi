// SPDX-License-Identifier: Apache-2.0
// Boundary: the indices of an empty buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_indices_empty(_ r: Recorder) {
    let i = Data().indices
    r.record("isEmpty", i.isEmpty)
    r.record("lowerBound", i.lowerBound)
}
