// SPDX-License-Identifier: Apache-2.0
// positions outside the path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_index_atposition_out_of_range(_ r: Recorder) {
    let c = NSIndexPath(indexes: [1, 2, 3], length: 3)
    let e = NSIndexPath()
    r.record("minusOne", c.index(atPosition: -1) == NSNotFound)
    r.record("max", c.index(atPosition: Int.max) == NSNotFound)
    r.record("empty0", e.index(atPosition: 0) == NSNotFound)
    r.record("atLength", c.index(atPosition: 3) == NSNotFound)
}
