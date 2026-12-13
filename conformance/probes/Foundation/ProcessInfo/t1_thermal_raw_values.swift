// SPDX-License-Identifier: Apache-2.0
// T1: the raw value of each of the four cases.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t1_thermal_raw_values(_ r: Recorder) {
    r.record("raw", [ProcessInfo.ThermalState.nominal.rawValue, ProcessInfo.ThermalState.fair.rawValue, ProcessInfo.ThermalState.serious.rawValue, ProcessInfo.ThermalState.critical.rawValue])
}
