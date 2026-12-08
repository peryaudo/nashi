// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull().isEqual(nil as Any?).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z2_isequal_nil(_ r: Recorder) {
    let o: Any? = nil as Any?
    r.record("equal", NSNull().isEqual(o))
}
