// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_request_after_content_mutation(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.title = "before"
    content.badge = 1
    let request = UNNotificationRequest(identifier: "mutated", content: content, trigger: nil)
    content.title = "after"
    content.badge = 2
    r.record("title", request.content.title)
    r.record("badge", request.content.badge?.intValue)
}
