// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_PowerStateDidChangeMessage_makeNotification(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { (m: ProcessInfo.PowerStateDidChangeMessage) -> Notification in ProcessInfo.PowerStateDidChangeMessage.makeNotification(m) }
        r.record("compiled", true)
    }
}
