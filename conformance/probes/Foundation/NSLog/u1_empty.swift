// SPDX-License-Identifier: Apache-2.0
// U1: the empty format.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_empty(_ r: Recorder) {
    NSLog("")
    r.record("returned", true)
}
