// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull().isEqual(NSNumber(value: 0.0)).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z2_isequal_number_zero_other(_ r: Recorder) {
    let o: Any? = NSNumber(value: 0.0)
    r.record("equal", NSNull().isEqual(o))
}
