// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_interval_repeating_minimum(_ r: Recorder) {
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: true)
    r.record("timeInterval", trigger.timeInterval)
    r.record("repeats", trigger.repeats)
}
