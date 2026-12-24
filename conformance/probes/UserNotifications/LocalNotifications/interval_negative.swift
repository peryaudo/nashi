// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_interval_negative(_ r: Recorder) {
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: -5, repeats: false)
    r.record("timeInterval", trigger.timeInterval)
    r.record("repeats", trigger.repeats)
}
