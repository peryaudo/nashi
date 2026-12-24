// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_delay_objects_keep_requested_values(_ r: Recorder) {
    let inputs: [(TimeInterval, Bool)] = [(0.5, false), (61.5, true), (1_000_000, false)]
    let made = inputs.map { UNTimeIntervalNotificationTrigger(timeInterval: $0.0, repeats: $0.1) }
    r.record("intervals", made.map { $0.timeInterval })
    r.record("repeats", made.map { $0.repeats })
    let before = Date()
    let next = made[2].nextTriggerDate()
    r.record("isNil", next == nil)
    r.record("offsetMatches", next.map { abs($0.timeIntervalSince(before) - 1_000_000) < 1 })
}
