// SPDX-License-Identifier: Apache-2.0
// U1: %@ with an NSNumber.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_nsnumber(_ r: Recorder) {
    NSLog("%@", NSNumber(value: 3))
    r.record("returned", true)
}
