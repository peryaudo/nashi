// SPDX-License-Identifier: Apache-2.0
// The count of a slice is the length of its range.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_of_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    r.record("count", d[2..<5].count)
}
