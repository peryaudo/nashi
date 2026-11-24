// SPDX-License-Identifier: Apache-2.0
// Two slices with the same bytes at different indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_two_slices_different_offsets(_ r: Recorder) {
    let d = Data([1, 2, 3, 1, 2, 3])
    r.record("equal", d[0..<3] == d[3..<6])
    r.record("unequal", d[0..<3] == d[1..<4])
}
