// SPDX-License-Identifier: Apache-2.0
// T1: thermalState read inside a background activity and after it.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t1_thermal_state_during_activity(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    var inside: Int?
    p.performActivity(options: .background, reason: "thermal") { inside = p.thermalState.rawValue }
    r.record("inside", inside)
    r.record("after", p.thermalState.rawValue)
}
