// SPDX-License-Identifier: Apache-2.0
// With .anchored and a range the match must begin where the range begins.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_anchored_in_range(_ r: Recorder) {
    let d = Data([1, 2, 3, 1, 2])
    let atThree = d.range(of: Data([1, 2]), options: .anchored, in: 3..<5)
    let atOne = d.range(of: Data([1, 2]), options: .anchored, in: 1..<5)
    r.record("rangeFrom3", atThree.map { [$0.lowerBound, $0.upperBound] })
    r.record("from1IsNil", atOne == nil)
}
