// SPDX-License-Identifier: Apache-2.0
// A needle of one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_single_byte(_ r: Recorder) {
    let d = Data([4, 5, 6, 5])
    let x = d.range(of: Data([5]))
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
