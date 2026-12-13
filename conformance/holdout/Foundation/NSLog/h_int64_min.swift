// SPDX-License-Identifier: Apache-2.0
// U1: a 64-bit signed boundary.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_h_int64_min(_ r: Recorder) {
    NSLog("%lld %d", Int64.min, Int32.min)
    r.record("returned", true)
}
