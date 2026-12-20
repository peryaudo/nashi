// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSetting_notSupported(_ r: Recorder) {
    let _: UNNotificationSetting = .notSupported
    let _: (UNNotificationSetting) -> Bool = { value in
        if case .notSupported = value { return true }
        return false
    }
    r.record("compiles", true)
}
