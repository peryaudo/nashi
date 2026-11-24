// SPDX-License-Identifier: Apache-2.0
// Boundary: a needle longer than the data.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_needle_longer(_ r: Recorder) {
    let d = Data([1, 2])
    let x = d.range(of: Data([1, 2, 3]))
    r.record("isNil", x == nil)
}
