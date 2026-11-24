// SPDX-License-Identifier: Apache-2.0
// A byte written into a slice is not seen in the parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_set_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[1..<4]
    s[2] = 77
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
