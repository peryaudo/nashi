// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_ThermalStateDidChangeMessage_name(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { () -> Notification.Name in ProcessInfo.ThermalStateDidChangeMessage.name }
        r.record("compiled", true)
    }
}
