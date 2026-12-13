// SPDX-License-Identifier: Apache-2.0
// U1: %@ with an NSArray.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_nsarray(_ r: Recorder) {
    NSLog("%@", [1, 2] as NSArray)
    r.record("returned", true)
}
