// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_twin_builds_compare_alike(_ r: Recorder) {
    func make(_ badge: Int, _ seconds: TimeInterval) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.body = "body"
        content.badge = NSNumber(value: badge)
        content.sound = .default
        return UNNotificationRequest(identifier: "twin", content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false))
    }
    let first = make(2, 45)
    r.record("request", first == make(2, 45))
    r.record("content", first.content == make(2, 45).content)
    r.record("trigger", first.trigger == make(2, 45).trigger)
    r.record("hash", first.hashValue == make(2, 45).hashValue)
    r.record("otherBadge", first == make(3, 45))
    r.record("otherDelay", first == make(2, 46))
    r.record("sounds", UNNotificationSound(named: UNNotificationSoundName("x.caf")) == UNNotificationSound(named: UNNotificationSoundName("y.caf")))
}
