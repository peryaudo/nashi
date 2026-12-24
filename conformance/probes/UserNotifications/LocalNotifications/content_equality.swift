// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_equality(_ r: Recorder) {
    func make(_ title: String, _ count: Int) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.userInfo = ["count": count]
        return content
    }
    let first = make("a", 1)
    let second = make("a", 1)
    r.record("equal", first == second)
    r.record("equalHash", first.hashValue == second.hashValue)
    r.record("otherTitle", first == make("b", 1))
    r.record("otherUserInfo", first == make("a", 2))
}
