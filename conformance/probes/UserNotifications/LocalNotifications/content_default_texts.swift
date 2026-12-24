// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_default_texts(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    r.record("title", content.title)
    r.record("subtitle", content.subtitle)
    r.record("body", content.body)
    r.record("userInfoCount", content.userInfo.count)
}
