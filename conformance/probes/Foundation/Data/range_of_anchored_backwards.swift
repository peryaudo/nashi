// SPDX-License-Identifier: Apache-2.0
// With .anchored and .backwards only a match at the end is found.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_anchored_backwards(_ r: Recorder) {
    let d = Data([1, 2, 3, 1, 2])
    let x = d.range(of: Data([1, 2]), options: [.anchored, .backwards])
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
