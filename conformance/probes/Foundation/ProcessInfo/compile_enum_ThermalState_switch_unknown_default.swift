// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_enum_ThermalState_switch_unknown_default(_ r: Recorder) {
    let all: [ProcessInfo.ThermalState] = [.nominal, .fair, .serious, .critical]
    var names: [String] = []
    for s in all {
        switch s {
        case .nominal: names.append("nominal")
        case .fair: names.append("fair")
        case .serious: names.append("serious")
        case .critical: names.append("critical")
        @unknown default: names.append("unknown")
        }
    }
    r.record("names", names)
}
