// SPDX-License-Identifier: Apache-2.0
// Z2: NSNull() == NSNull().
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z2_eq(_ r: Recorder) {
    r.record("equal", NSNull() == NSNull())
}
