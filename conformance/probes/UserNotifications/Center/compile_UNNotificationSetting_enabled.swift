// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSetting_enabled(_ r: Recorder) {
    let _: UNNotificationSetting = .enabled
    let _: (UNNotificationSetting) -> Bool = { value in
        if case .enabled = value { return true }
        return false
    }
    r.record("compiles", true)
}
