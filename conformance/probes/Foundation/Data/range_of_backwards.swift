// SPDX-License-Identifier: Apache-2.0
// With .backwards the search starts from the end.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_backwards(_ r: Recorder) {
    let d = Data([1, 2, 1, 2, 1, 2])
    let x = d.range(of: Data([1, 2]), options: .backwards)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
