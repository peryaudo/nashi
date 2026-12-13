// SPDX-License-Identifier: Apache-2.0
// single-node subscript read and write of the last position.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_subscript_set_last_and_read(_ r: Recorder) {
    var p: IndexPath = [4, 5, 6]
    r.record("read", [p[0], p[1], p[2]])
    p[2] = -1
    r.record("after", Array(p))
}
