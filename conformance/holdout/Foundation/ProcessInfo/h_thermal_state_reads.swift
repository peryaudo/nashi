// SPDX-License-Identifier: Apache-2.0
// Holdout: thermalState across reads.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_thermal_state_reads(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let reads = (0..<4).map { _ in p.thermalState.rawValue }
    r.record("distinct", Set(reads).count)
}
