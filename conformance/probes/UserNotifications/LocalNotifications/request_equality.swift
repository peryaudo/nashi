// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_request_equality(_ r: Recorder) {
    func make(_ identifier: String, _ title: String) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        return UNNotificationRequest(identifier: identifier, content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 90, repeats: false))
    }
    let first = make("id", "t")
    let second = make("id", "t")
    r.record("equal", first == second)
    r.record("equalHash", first.hashValue == second.hashValue)
    r.record("otherIdentifier", first == make("other", "t"))
    r.record("otherContent", first == make("id", "u"))
}
