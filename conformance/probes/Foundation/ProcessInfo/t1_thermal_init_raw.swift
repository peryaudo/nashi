// SPDX-License-Identifier: Apache-2.0
// T1: ThermalState(rawValue:) for -1, 0 to 4 and Int.max.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t1_thermal_init_raw(_ r: Recorder) {
    let inputs = [-1, 0, 1, 2, 3, 4, Int.max]
    r.record("cases", inputs.map { ProcessInfo.ThermalState(rawValue: $0)?.rawValue })
}
