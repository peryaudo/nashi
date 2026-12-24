// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_presentation_option_raw_values(_ r: Recorder) {
    r.record("badge", UNNotificationPresentationOptions.badge.rawValue)
    r.record("sound", UNNotificationPresentationOptions.sound.rawValue)
    r.record("alert", UNNotificationPresentationOptions.alert.rawValue)
    r.record("list", UNNotificationPresentationOptions.list.rawValue)
    r.record("banner", UNNotificationPresentationOptions.banner.rawValue)
    let all: UNNotificationPresentationOptions = [.badge, .sound, .alert, .list, .banner]
    r.record("union", all.rawValue)
    r.record("unknown", UNNotificationPresentationOptions(rawValue: UInt.max).rawValue)
    r.record("empty", UNNotificationPresentationOptions().rawValue)
    r.record("alertContainsBanner", UNNotificationPresentationOptions.alert.contains(.banner))
}
