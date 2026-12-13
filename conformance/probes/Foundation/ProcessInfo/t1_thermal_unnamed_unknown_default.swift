// SPDX-License-Identifier: Apache-2.0
// T1: a ThermalState built from the unnamed raw value 4 (if the initializer yields one) reaches @unknown default.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t1_thermal_unnamed_unknown_default(_ r: Recorder) {
    let s = ProcessInfo.ThermalState(rawValue: 4)
    r.record("made", s != nil)
    guard let s else { return }
    var code = -2
    switch s {
    case .nominal: code = 0
    case .fair: code = 1
    case .serious: code = 2
    case .critical: code = 3
    @unknown default: code = -1
    }
    r.record("code", code)
}
