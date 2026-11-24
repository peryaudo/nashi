// SPDX-License-Identifier: Apache-2.0
// Boundary: the data found in itself.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_whole(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let x = d.range(of: d)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
