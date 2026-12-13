// SPDX-License-Identifier: Apache-2.0
// T1: thermalState in the simulator.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t1_thermal_state(_ r: Recorder) {
    let s = ProcessInfo.processInfo.thermalState
    r.record("nominal", s == .nominal)
    r.record("raw", s.rawValue)
}
