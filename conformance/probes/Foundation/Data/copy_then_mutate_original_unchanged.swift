// SPDX-License-Identifier: Apache-2.0
// Interaction: a copy made before several kinds of writes keeps the old bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_then_mutate_original_unchanged(_ r: Recorder) {
    var d = Data([1, 2, 3])
    let before = d
    d[0] = 9
    d.append(Data([4]))
    d.resetBytes(in: 1..<2)
    r.record("before", Array(before))
    r.record("after", Array(d))
}
