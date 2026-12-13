// SPDX-License-Identifier: Apache-2.0
// U1: %@ with a Swift String.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u1_swift_string(_ r: Recorder) {
    NSLog("%@", "swift string")
    r.record("returned", true)
}
