// SPDX-License-Identifier: Apache-2.0
// U1: %d with a negative Int32.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_int32(_ r: Recorder) {
    NSLog("%d", Int32(-7))
    r.record("returned", true)
}
