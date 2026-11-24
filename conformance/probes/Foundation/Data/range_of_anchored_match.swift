// SPDX-License-Identifier: Apache-2.0
// With .anchored a match at the start is found.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_anchored_match(_ r: Recorder) {
    let d = Data([1, 2, 3, 1, 2])
    let x = d.range(of: Data([1, 2]), options: .anchored)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
