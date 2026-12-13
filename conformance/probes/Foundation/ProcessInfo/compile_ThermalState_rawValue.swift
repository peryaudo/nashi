// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ThermalState_rawValue(_ r: Recorder) {
    let f: (Int) -> ProcessInfo.ThermalState? = { ProcessInfo.ThermalState(rawValue: $0) }
    let g: KeyPath<ProcessInfo.ThermalState, Int> = \ProcessInfo.ThermalState.rawValue
    _ = (f, g)
    r.record("compiled", true)
}
