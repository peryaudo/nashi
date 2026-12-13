// SPDX-License-Identifier: Apache-2.0
// ProcessInfo.ThermalState is accepted where BitwiseCopyable is required.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_conforms_ThermalState_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_: T.Type) {}
    require(ProcessInfo.ThermalState.self)
    r.record("compiled", true)
}
