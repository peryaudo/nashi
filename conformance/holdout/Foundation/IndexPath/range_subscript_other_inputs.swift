// SPDX-License-Identifier: Apache-2.0
// range subscript with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_subscript_other_inputs(_ r: Recorder) {
    var p: IndexPath = [5, 6, 7, 8, 9]
    r.record("mid", Array(p[2..<5]))
    p[0..<2] = [1]
    r.record("replaced", Array(p))
}
