// SPDX-License-Identifier: Apache-2.0
// Boundary: a match that the range cuts through is not found.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_in_range_cut_match(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let x = d.range(of: Data([3, 4]), in: 0..<3)
    r.record("isNil", x == nil)
}
