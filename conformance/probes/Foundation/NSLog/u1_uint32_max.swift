// SPDX-License-Identifier: Apache-2.0
// U1: %u with UInt32.max.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_uint32_max(_ r: Recorder) {
    NSLog("%u", UInt32.max)
    r.record("returned", true)
}
