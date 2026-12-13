// SPDX-License-Identifier: Apache-2.0
// T2: isLowPowerModeEnabled read inside a userInitiated activity and after it.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t2_low_power_during_activity(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    var inside: Bool?
    p.performActivity(options: .userInitiated, reason: "low power") { inside = p.isLowPowerModeEnabled }
    r.record("inside", inside)
    r.record("after", p.isLowPowerModeEnabled)
}
