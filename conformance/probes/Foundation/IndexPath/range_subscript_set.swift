// SPDX-License-Identifier: Apache-2.0
// range subscript replace.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_subscript_set(_ r: Recorder) {
    var a: IndexPath = [1, 2, 3]
    a[1..<2] = [7, 8, 9]
    var b: IndexPath = [1, 2, 3]
    b[0..<3] = []
    var c: IndexPath = [1, 2, 3]
    c[3..<3] = [4]
    var d: IndexPath = [1, 2, 3]
    d[0..<0] = [0]
    r.record("a", Array(a))
    r.record("b", Array(b))
    r.record("c", Array(c))
    r.record("d", Array(d))
}
