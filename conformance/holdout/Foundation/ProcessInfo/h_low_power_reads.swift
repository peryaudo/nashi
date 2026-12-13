// SPDX-License-Identifier: Apache-2.0
// Holdout: isLowPowerModeEnabled across several reads.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_low_power_reads(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    r.record("reads", (0..<3).map { _ in p.isLowPowerModeEnabled })
}
