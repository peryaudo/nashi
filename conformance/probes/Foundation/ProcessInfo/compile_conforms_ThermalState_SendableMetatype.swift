// SPDX-License-Identifier: Apache-2.0
// ProcessInfo.ThermalState is accepted where SendableMetatype is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ThermalState_SendableMetatype(_ r: Recorder) {
    func require<T: SendableMetatype>(_: T.Type) {}
    require(ProcessInfo.ThermalState.self)
    r.record("compiled", true)
}
