// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ThermalStateDidChangeMessage_init(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let f: () -> ProcessInfo.ThermalStateDidChangeMessage = ProcessInfo.ThermalStateDidChangeMessage.init
        _ = f
        r.record("compiled", true)
    }
}
