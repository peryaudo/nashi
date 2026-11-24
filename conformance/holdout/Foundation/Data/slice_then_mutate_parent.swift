// SPDX-License-Identifier: Apache-2.0
// A slice taken before the parent is written keeps the old bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_slice_then_mutate_parent(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let s = d[1..<3]
    d[1] = 9
    d[2] = 9
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
