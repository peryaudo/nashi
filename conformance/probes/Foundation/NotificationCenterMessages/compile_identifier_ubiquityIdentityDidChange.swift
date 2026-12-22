// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_identifier_ubiquityIdentityDidChange(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _ = { () -> NotificationCenter.BaseMessageIdentifier<FileManager.UbiquityIdentityDidChangeMessage> in
            func take<I: NotificationCenter.MessageIdentifier>(_ i: I) -> I { i }
            return take(.ubiquityIdentityDidChange)
        }
        r.record("compiled", true)
    }
}
