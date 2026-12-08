// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull().isEqual(NSNumber(value: false)).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z2_isequal_number_false(_ r: Recorder) {
    let o: Any? = NSNumber(value: false)
    r.record("equal", NSNull().isEqual(o))
}
