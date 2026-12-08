// SPDX-License-Identifier: Apache-2.0
// Z1: NSNull() === NSNull().
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z1_two_null_identical(_ r: Recorder) {
    let a = NSNull()
    let b = NSNull()
    r.record("identical", a === b)
}
