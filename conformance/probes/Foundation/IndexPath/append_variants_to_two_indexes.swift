// SPDX-License-Identifier: Apache-2.0
// append of path, array and element to [1, 2].
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_append_variants_to_two_indexes(_ r: Recorder) {
    let operands: [[Int]] = [[], [3], [3, 4], [3, 4, 5]]
    var viaPath: [[Int]] = []
    var viaArray: [[Int]] = []
    for o in operands {
        var a: IndexPath = [1, 2]
        a.append(IndexPath(indexes: o))
        viaPath.append(Array(a))
        var b: IndexPath = [1, 2]
        b.append(o)
        viaArray.append(Array(b))
    }
    var e: IndexPath = [1, 2]
    e.append(9)
    r.record("path", viaPath)
    r.record("array", viaArray)
    r.record("element", Array(e))
}
