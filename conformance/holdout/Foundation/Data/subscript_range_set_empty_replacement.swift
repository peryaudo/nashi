// SPDX-License-Identifier: Apache-2.0
// Assigning an empty Data through the range subscript.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_set_empty_replacement(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d[1..<3] = Data()
    r.record("bytes", Array(d))
}
