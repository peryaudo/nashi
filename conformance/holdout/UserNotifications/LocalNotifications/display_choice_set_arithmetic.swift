// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_display_choice_set_arithmetic(_ r: Recorder) {
    let pair: UNNotificationPresentationOptions = [.list, .sound]
    r.record("pair", pair.rawValue)
    r.record("minus", pair.subtracting(.sound).rawValue)
    r.record("joined", pair.union([.badge, .banner]).rawValue)
    r.record("shared", pair.intersection([.sound, .alert]).rawValue)
    r.record("high", UNNotificationPresentationOptions(rawValue: 1 << 40).rawValue)
}
