// SPDX-License-Identifier: Apache-2.0
// U1: %@ with an NSString.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_nsstring(_ r: Recorder) {
    NSLog("%@", NSString(string: "ns"))
    r.record("returned", true)
}
