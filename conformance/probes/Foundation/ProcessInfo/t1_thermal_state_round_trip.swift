// SPDX-License-Identifier: Apache-2.0
// T1: the raw value of thermalState makes the same case, and a second read agrees.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t1_thermal_state_round_trip(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let state = p.thermalState
    r.record("round_trip", ProcessInfo.ThermalState(rawValue: state.rawValue) == state)
    r.record("same", state == p.thermalState)
}
