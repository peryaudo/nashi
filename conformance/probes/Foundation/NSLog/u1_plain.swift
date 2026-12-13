// SPDX-License-Identifier: Apache-2.0
// U1: a format without specifiers.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_plain(_ r: Recorder) {
    NSLog("plain")
    r.record("returned", true)
}
