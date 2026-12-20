// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_alertStyle(_ r: Recorder) {
    let _: (UNNotificationSettings) -> UNAlertStyle = { $0.alertStyle }
    r.record("compiles", true)
}
