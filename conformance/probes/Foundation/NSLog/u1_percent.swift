// SPDX-License-Identifier: Apache-2.0
// U1: an escaped percent sign.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_percent(_ r: Recorder) {
    NSLog("%%")
    r.record("returned", true)
}
