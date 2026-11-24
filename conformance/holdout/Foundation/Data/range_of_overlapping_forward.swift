// SPDX-License-Identifier: Apache-2.0
// Overlapping matches searched forwards.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_overlapping_forward(_ r: Recorder) {
    let d = Data([7, 7, 7, 7])
    let x = d.range(of: Data([7, 7, 7]))
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
