// SPDX-License-Identifier: Apache-2.0
// A slice taken before the parent is written keeps the old bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_slice_then_write_parent(_ r: Recorder) {
    var d = Data([5, 6, 7, 8, 9])
    let s = d[2...]
    d[4] = 0
    d.append(Data([1]))
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
