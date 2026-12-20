// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_alertSetting(_ r: Recorder) {
    let _: (UNNotificationSettings) -> UNNotificationSetting = { $0.alertSetting }
    r.record("compiles", true)
}
