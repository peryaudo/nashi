// SPDX-License-Identifier: Apache-2.0
// appending returns a new path and leaves the receiver.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_appending_leaves_receiver_unchanged(_ r: Recorder) {
    let base: IndexPath = [1, 2]
    let x = base.appending(3)
    let y = base.appending(IndexPath(indexes: [3, 4]))
    let z = base.appending([5, 6, 7])
    let w = base.appending(IndexPath())
    r.record("base", Array(base))
    r.record("x", Array(x))
    r.record("y", Array(y))
    r.record("z", Array(z))
    r.record("w", Array(w))
}
