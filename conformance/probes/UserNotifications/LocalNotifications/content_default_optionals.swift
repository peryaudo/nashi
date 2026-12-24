// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_default_optionals(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    r.record("badgeIsNil", content.badge == nil)
    r.record("soundIsNil", content.sound == nil)
    r.record("targetIsNil", content.targetContentIdentifier == nil)
    r.record("target", content.targetContentIdentifier)
}
