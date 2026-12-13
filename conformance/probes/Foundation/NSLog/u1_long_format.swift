// SPDX-License-Identifier: Apache-2.0
// U1: a format of 10,000 characters.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_long_format(_ r: Recorder) {
    NSLog(String(repeating: "a", count: 10_000))
    r.record("returned", true)
}
