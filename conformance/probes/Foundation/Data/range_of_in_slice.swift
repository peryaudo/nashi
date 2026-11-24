// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the indexes of a match found in a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_in_slice(_ r: Recorder) {
    let d = Data([0, 0, 1, 2, 3, 4])
    let s = d[2...]
    let x = s.range(of: Data([3, 4]))
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
