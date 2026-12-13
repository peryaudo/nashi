// SPDX-License-Identifier: Apache-2.0
// U1: %f, %e and %g with a Double.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_floats(_ r: Recorder) {
    NSLog("%f %e %g", 1.5, 1.5, 1.5)
    r.record("returned", true)
}
