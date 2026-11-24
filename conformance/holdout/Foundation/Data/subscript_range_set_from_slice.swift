// SPDX-License-Identifier: Apache-2.0
// Assigning a slice of another buffer through the range subscript.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_set_from_slice(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    let other = Data([10, 20, 30, 40])
    d[0..<2] = other[2..<4]
    r.record("bytes", Array(d))
}
