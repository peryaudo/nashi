// SPDX-License-Identifier: Apache-2.0
// length and index(atPosition:) for several objects.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_length_and_index_atposition_basic(_ r: Recorder) {
    let a = NSIndexPath()
    let b = NSIndexPath(index: 4)
    let c = NSIndexPath(indexes: [1, 2, 3], length: 3)
    r.record("lengths", [a.length, b.length, c.length])
    r.record("b", [b.index(atPosition: 0), b.index(atPosition: 1)])
    r.record("c", [c.index(atPosition: 0), c.index(atPosition: 2), c.index(atPosition: 3)])
}
