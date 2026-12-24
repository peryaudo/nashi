// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_badge_values(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.badge = 0
    r.record("zero", content.badge?.intValue)
    content.badge = 7
    r.record("seven", content.badge?.intValue)
    content.badge = -3
    r.record("negative", content.badge?.intValue)
    content.badge = nil
    r.record("clearedIsNil", content.badge == nil)
}
