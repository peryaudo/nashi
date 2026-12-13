// SPDX-License-Identifier: Apache-2.0
// T2: isLowPowerModeEnabled on two reads with a rename between them.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t2_low_power_across_reads(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let original = p.processName
    let first = p.isLowPowerModeEnabled
    p.processName = "nashi-power"
    let second = p.isLowPowerModeEnabled
    p.processName = original
    r.record("reads", [first, second])
}
