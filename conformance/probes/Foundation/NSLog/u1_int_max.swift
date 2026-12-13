// SPDX-License-Identifier: Apache-2.0
// U1: %ld with Int.max.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_int_max(_ r: Recorder) {
    NSLog("%ld", Int.max)
    r.record("returned", true)
}
