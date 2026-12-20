// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_notification_setting_raw_cases(_ r: Recorder) {
    let cases: [UNNotificationSetting] = [.notSupported, .disabled, .enabled]
    r.record("raw_values", cases.map { $0.rawValue })
}
