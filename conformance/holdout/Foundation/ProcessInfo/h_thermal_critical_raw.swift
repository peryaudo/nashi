// SPDX-License-Identifier: Apache-2.0
// Holdout: raw values mapped back.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_thermal_critical_raw(_ r: Recorder) {
    r.record("back", [0, 1, 2, 3].map { ProcessInfo.ThermalState(rawValue: $0).map { $0.rawValue } })
}
