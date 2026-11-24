// SPDX-License-Identifier: Apache-2.0
// With .backwards and a range the last match inside the range is returned.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_backwards_in_range(_ r: Recorder) {
    let d = Data([1, 2, 1, 2, 1, 2])
    let x = d.range(of: Data([1, 2]), options: .backwards, in: 0..<4)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
