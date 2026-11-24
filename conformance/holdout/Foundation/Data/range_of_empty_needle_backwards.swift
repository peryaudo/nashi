// SPDX-License-Identifier: Apache-2.0
// A search backwards for an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_empty_needle_backwards(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let x = d.range(of: Data(), options: .backwards)
    r.record("isNil", x == nil)
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
