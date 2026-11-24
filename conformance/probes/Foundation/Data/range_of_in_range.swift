// SPDX-License-Identifier: Apache-2.0
// The search is limited to the given range.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_in_range(_ r: Recorder) {
    let d = Data([1, 2, 3, 1, 2, 3])
    let x = d.range(of: Data([1, 2]), in: 1..<6)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
