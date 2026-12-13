// SPDX-License-Identifier: Apache-2.0
// append an element to the empty path, and repeatedly.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_append_element_to_empty(_ r: Recorder) {
    var p = IndexPath()
    p.append(0)
    let one = Array(p)
    p.append(-4)
    p.append(Int.max)
    r.record("one", one)
    r.record("three", Array(p))
}
