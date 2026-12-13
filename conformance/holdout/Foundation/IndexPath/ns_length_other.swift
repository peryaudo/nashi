// SPDX-License-Identifier: Apache-2.0
// length of other objects.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_length_other(_ r: Recorder) {
    let a = NSIndexPath(index: 0)
    let b = NSIndexPath(indexes: [9, 8, 7, 6], length: 4)
    r.record("a", [a.length, a.index(atPosition: 0)])
    r.record("b", [b.length, b.index(atPosition: 3), b.index(atPosition: 4) == NSNotFound ? -1 : 0])
}
