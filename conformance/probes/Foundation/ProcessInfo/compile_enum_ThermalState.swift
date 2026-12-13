// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_enum_ThermalState(_ r: Recorder) {
    let all: [ProcessInfo.ThermalState] = [.nominal, .fair, .serious, .critical]
    _ = all
    r.record("compiled", true)
}
