// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_trigger_equality(_ r: Recorder) {
    let first = UNTimeIntervalNotificationTrigger(timeInterval: 70, repeats: true)
    let second = UNTimeIntervalNotificationTrigger(timeInterval: 70, repeats: true)
    r.record("equal", first == second)
    r.record("equalHash", first.hashValue == second.hashValue)
    r.record("otherInterval", first == UNTimeIntervalNotificationTrigger(timeInterval: 71, repeats: true))
    r.record("otherRepeats", first == UNTimeIntervalNotificationTrigger(timeInterval: 70, repeats: false))
    var parts = DateComponents()
    parts.hour = 9
    let third = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
    let fourth = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
    r.record("calendarEqual", third == fourth)
    r.record("calendarEqualHash", third.hashValue == fourth.hashValue)
}
