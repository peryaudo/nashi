// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull().isEqual(NSNull()).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z2_isequal_null(_ r: Recorder) {
    let o: Any? = NSNull()
    r.record("equal", NSNull().isEqual(o))
}
