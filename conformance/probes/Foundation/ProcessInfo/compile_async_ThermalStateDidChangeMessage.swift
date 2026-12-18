// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_async_ThermalStateDidChangeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<T: NotificationCenter.AsyncMessage>(_: T.Type) where T.Subject == ProcessInfo {}
        require(ProcessInfo.ThermalStateDidChangeMessage.self)
        r.record("compiled", true)
    }
}
