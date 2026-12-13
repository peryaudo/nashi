// SPDX-License-Identifier: Apache-2.0
// adding and removing with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_adding_removing_other(_ r: Recorder) {
    let p = NSIndexPath(indexes: [5, 6, 7, 8], length: 4)
    r.record("added", Array(p.adding(9)))
    r.record("removed", Array(p.removingLastIndex()))
    r.record("addedToOne", Array(NSIndexPath(index: 3).adding(4)))
}
