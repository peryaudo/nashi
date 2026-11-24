// SPDX-License-Identifier: Apache-2.0
// indices is the range from startIndex to endIndex.
import Foundation
import ProbeKit

func probe_Foundation_Data_indices_basic(_ r: Recorder) {
    let i = Data([1, 2, 3]).indices
    r.record("lowerBound", i.lowerBound)
    r.record("upperBound", i.upperBound)
}
