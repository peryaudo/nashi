// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_interval_next_date_unscheduled(_ r: Recorder) {
    let before = Date()
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 100, repeats: false)
    let first = trigger.nextTriggerDate()
    r.record("isNil", first == nil)
    r.record("aboutNowPlusInterval", first.map { abs($0.timeIntervalSince(before) - 100) < 1 })
    ProbeRunLoop.run(for: 0.25)
    let second = trigger.nextTriggerDate()
    r.record("secondIsNil", second == nil)
    r.record("moved", first.flatMap { a in second.map { $0.timeIntervalSince(a) > 0.1 } })
    r.record("unchanged", first == second)
}
