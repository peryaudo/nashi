// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_soundSetting(_ r: Recorder) {
    let _: (UNNotificationSettings) -> UNNotificationSetting = { $0.soundSetting }
    r.record("compiles", true)
}
