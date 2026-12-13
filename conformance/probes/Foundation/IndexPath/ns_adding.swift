// SPDX-License-Identifier: Apache-2.0
// adding(_:) results.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_adding(_ r: Recorder) {
    let e = NSIndexPath()
    let p = NSIndexPath(indexes: [1, 2], length: 2)
    r.record("empty", [0, -1, Int.max].map { Array(e.adding($0)) })
    r.record("two", [0, -1, Int.max].map { Array(p.adding($0)) })
    r.record("receiverLength", p.length)
}
