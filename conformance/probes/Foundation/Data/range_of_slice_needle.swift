// SPDX-License-Identifier: Apache-2.0
// Interaction: a needle that is a slice with a first index other than 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_slice_needle(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let other = Data([9, 9, 4, 5])
    let x = d.range(of: other[2...])
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
