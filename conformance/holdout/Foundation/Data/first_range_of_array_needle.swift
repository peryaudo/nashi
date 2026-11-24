// SPDX-License-Identifier: Apache-2.0
// firstRange(of:) with an array as the bytes to find.
import Foundation
import ProbeKit

func probe_Foundation_Data_first_range_of_array_needle(_ r: Recorder) {
    let d = Data([4, 5, 6, 7])
    let a = d.firstRange(of: [6, 7] as [UInt8])
    r.record("firstRange", a.map { [$0.lowerBound, $0.upperBound] })
}
