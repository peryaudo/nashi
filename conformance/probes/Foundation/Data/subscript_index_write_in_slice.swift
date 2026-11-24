// SPDX-License-Identifier: Apache-2.0
// A byte written into a slice is not seen in the parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_write_in_slice(_ r: Recorder) {
    let d = Data([5, 6, 7, 8])
    var s = d[2...]
    s[3] = 0
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
