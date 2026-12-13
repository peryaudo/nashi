// SPDX-License-Identifier: Apache-2.0
// U1: a format of 1,000 characters without a specifier.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_format_1000(_ r: Recorder) {
    NSLog(String(repeating: "a", count: 1_000))
    r.record("returned", true)
}
