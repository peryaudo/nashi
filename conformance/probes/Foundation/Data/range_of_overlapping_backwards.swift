// SPDX-License-Identifier: Apache-2.0
// Overlapping matches searched backwards.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_overlapping_backwards(_ r: Recorder) {
    let d = Data([1, 1, 1])
    let x = d.range(of: Data([1, 1]), options: .backwards)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
