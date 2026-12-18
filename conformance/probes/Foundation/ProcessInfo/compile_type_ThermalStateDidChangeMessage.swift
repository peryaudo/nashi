// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_type_ThermalStateDidChangeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: ProcessInfo.ThermalStateDidChangeMessage.Type = ProcessInfo.ThermalStateDidChangeMessage.self
        r.record("compiled", true)
    }
}
