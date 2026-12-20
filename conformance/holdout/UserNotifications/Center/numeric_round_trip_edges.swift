// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_numeric_round_trip_edges(_ r: Recorder) {
    for input in [-2, 6, 11] {
        r.record("status_\(input)", UNAuthorizationStatus(rawValue: input)?.rawValue)
        r.record("setting_\(input)", UNNotificationSetting(rawValue: input)?.rawValue)
        r.record("style_\(input)", UNAlertStyle(rawValue: input)?.rawValue)
        r.record("previews_\(input)", UNShowPreviewsSetting(rawValue: input)?.rawValue)
    }
}
