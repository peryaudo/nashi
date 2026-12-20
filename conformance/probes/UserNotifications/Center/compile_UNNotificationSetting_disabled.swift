// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSetting_disabled(_ r: Recorder) {
    let _: UNNotificationSetting = .disabled
    let _: (UNNotificationSetting) -> Bool = { value in
        if case .disabled = value { return true }
        return false
    }
    r.record("compiles", true)
}
