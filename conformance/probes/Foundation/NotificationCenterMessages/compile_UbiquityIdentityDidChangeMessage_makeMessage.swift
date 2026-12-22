// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_UbiquityIdentityDidChangeMessage_makeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { @MainActor (n: Notification) -> FileManager.UbiquityIdentityDidChangeMessage? in FileManager.UbiquityIdentityDidChangeMessage.makeMessage(n) }
        r.record("compiled", true)
    }
}
