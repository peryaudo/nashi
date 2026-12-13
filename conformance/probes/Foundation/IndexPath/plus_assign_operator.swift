// SPDX-License-Identifier: Apache-2.0
// += of paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_plus_assign_operator(_ r: Recorder) {
    var a: IndexPath = [1, 2]
    a += [3]
    let first = Array(a)
    a += []
    let second = Array(a)
    var e = IndexPath()
    e += [4, 5, 6]
    r.record("first", first)
    r.record("second", second)
    r.record("fromEmpty", Array(e))
}
