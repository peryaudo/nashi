// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_request_with_non_property_list_userinfo(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.userInfo = ["object": NSObject(), "plain": "kept"]
    let request = UNNotificationRequest(identifier: "unadded", content: content, trigger: nil)
    r.record("contentKeys", content.userInfo.keys.map { "\\($0)" }.sorted())
    r.record("requestKeys", request.content.userInfo.keys.map { "\\($0)" }.sorted())
}
