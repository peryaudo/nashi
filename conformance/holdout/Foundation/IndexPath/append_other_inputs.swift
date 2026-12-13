// SPDX-License-Identifier: Apache-2.0
// append and + with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_append_other_inputs(_ r: Recorder) {
    var a: IndexPath = [0]
    a.append([1, 2, 3, 4])
    var b = IndexPath(index: 5)
    b += IndexPath(indexes: [6])
    r.record("a", Array(a))
    r.record("b", Array(b))
    r.record("sum", Array(IndexPath(indexes: [8]) + IndexPath(indexes: [9, 10])))
}
