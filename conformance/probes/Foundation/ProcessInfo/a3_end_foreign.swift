// SPDX-License-Identifier: Apache-2.0
// A3: ending an object that is not an activity token.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_a3_end_foreign(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let foreign = NSObject()
    p.endActivity(foreign)
    r.record("returned", true)
    withExtendedLifetime(foreign) {}
}
