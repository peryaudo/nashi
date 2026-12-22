// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_UbiquityIdentityDidChangeMessage_makeNotification(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { @MainActor (m: FileManager.UbiquityIdentityDidChangeMessage) -> Notification in FileManager.UbiquityIdentityDidChangeMessage.makeNotification(m) }
        r.record("compiled", true)
    }
}
