// SPDX-License-Identifier: Apache-2.0
// Assigning through the range subscript replaces the bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_set_same_length(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d[1..<3] = Data([8, 9])
    r.record("bytes", Array(d))
}
