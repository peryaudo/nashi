// SPDX-License-Identifier: Apache-2.0
// The indices of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_indices_of_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let i = d[1..<4].indices
    r.record("lowerBound", i.lowerBound)
    r.record("upperBound", i.upperBound)
}
