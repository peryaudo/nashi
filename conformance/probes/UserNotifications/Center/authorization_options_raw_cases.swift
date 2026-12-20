// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_authorization_options_raw_cases(_ r: Recorder) {
    r.record("badge", UNAuthorizationOptions.badge.rawValue)
    r.record("sound", UNAuthorizationOptions.sound.rawValue)
    r.record("alert", UNAuthorizationOptions.alert.rawValue)
    r.record("carPlay", UNAuthorizationOptions.carPlay.rawValue)
    r.record("criticalAlert", UNAuthorizationOptions.criticalAlert.rawValue)
    r.record("providesAppNotificationSettings", UNAuthorizationOptions.providesAppNotificationSettings.rawValue)
    r.record("provisional", UNAuthorizationOptions.provisional.rawValue)
    r.record("announcement", UNAuthorizationOptions.announcement.rawValue)
    r.record("timeSensitive", UNAuthorizationOptions.timeSensitive.rawValue)
}
