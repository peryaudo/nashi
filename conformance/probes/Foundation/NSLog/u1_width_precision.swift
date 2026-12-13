// SPDX-License-Identifier: Apache-2.0
// U1: width, zero and precision flags.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_width_precision(_ r: Recorder) {
    NSLog("%05d|%-6d|%.2f|%8.3f", Int32(42), Int32(-3), 2.5, -0.125)
    r.record("returned", true)
}
