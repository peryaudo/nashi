// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_ThermalStateDidChangeMessage_makeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { (n: Notification) -> ProcessInfo.ThermalStateDidChangeMessage? in ProcessInfo.ThermalStateDidChangeMessage.makeMessage(n) }
        r.record("compiled", true)
    }
}
