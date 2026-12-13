// SPDX-License-Identifier: Apache-2.0
// append of each operand kind to the empty path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_append_variants_to_empty(_ r: Recorder) {
    let operands: [[Int]] = [[], [3], [3, 4], [3, 4, 5]]
    var viaPath: [[Int]] = []
    var viaArray: [[Int]] = []
    for o in operands {
        var a = IndexPath()
        a.append(IndexPath(indexes: o))
        viaPath.append(Array(a))
        var b = IndexPath()
        b.append(o)
        viaArray.append(Array(b))
    }
    r.record("path", viaPath)
    r.record("array", viaArray)
}
