// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull().isEqual(NSArray()).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z2_isequal_empty_array(_ r: Recorder) {
    let o: Any? = NSArray()
    r.record("equal", NSNull().isEqual(o))
}
