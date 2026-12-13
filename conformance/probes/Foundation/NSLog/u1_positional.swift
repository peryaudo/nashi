// SPDX-License-Identifier: Apache-2.0
// U1: positional specifiers.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_positional(_ r: Recorder) {
    NSLog("%2$@ %1$@", "a", "b")
    r.record("returned", true)
}
