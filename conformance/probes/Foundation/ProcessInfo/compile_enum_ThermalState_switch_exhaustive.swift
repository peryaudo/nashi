// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_enum_ThermalState_switch_exhaustive(_ r: Recorder) {
    let all: [ProcessInfo.ThermalState] = [.nominal, .fair, .serious, .critical]
    var codes: [Int] = []
    for s in all {
        switch s {
        case .nominal: codes.append(0)
        case .fair: codes.append(1)
        case .serious: codes.append(2)
        case .critical: codes.append(3)
        @unknown default: codes.append(-1)
        }
    }
    r.record("codes", codes)
}
