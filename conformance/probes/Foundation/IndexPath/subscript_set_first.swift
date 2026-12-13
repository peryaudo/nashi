// SPDX-License-Identifier: Apache-2.0
// single-node subscript write.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_subscript_set_first(_ r: Recorder) {
    var a: IndexPath = [1]
    var b: IndexPath = [1, 2]
    var c: IndexPath = [1, 2, 3]
    a[0] = 9
    b[0] = 9
    c[0] = 9
    r.record("a", Array(a))
    r.record("b", Array(b))
    r.record("c", Array(c))
}
