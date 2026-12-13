// SPDX-License-Identifier: Apache-2.0
// U1: a text of 1,000 characters filled in through %@.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_argument_1000(_ r: Recorder) {
    NSLog("%@", String(repeating: "b", count: 1_000))
    r.record("returned", true)
}
