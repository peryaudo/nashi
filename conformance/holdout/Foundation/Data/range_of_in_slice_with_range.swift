// SPDX-License-Identifier: Apache-2.0
// A search in a slice, limited to a range in the slice's indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_in_slice_with_range(_ r: Recorder) {
    let d = Data([5, 6, 5, 6, 5, 6, 5, 6])
    let s = d[2...]
    let x = s.range(of: Data([5, 6]), in: 3..<8)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
