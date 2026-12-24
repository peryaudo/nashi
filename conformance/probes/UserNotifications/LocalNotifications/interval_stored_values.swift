// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_interval_stored_values(_ r: Recorder) {
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600.25, repeats: false)
    r.record("timeInterval", trigger.timeInterval)
    r.record("repeats", trigger.repeats)
}
