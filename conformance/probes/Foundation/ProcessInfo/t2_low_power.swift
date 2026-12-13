// SPDX-License-Identifier: Apache-2.0
// T2: isLowPowerModeEnabled in the simulator.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t2_low_power(_ r: Recorder) {
    r.record("enabled", ProcessInfo.processInfo.isLowPowerModeEnabled)
}
