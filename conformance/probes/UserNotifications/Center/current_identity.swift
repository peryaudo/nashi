// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_current_identity(_ r: Recorder) {
    let first = UNUserNotificationCenter.current()
    let second = UNUserNotificationCenter.current()
    r.record("identical", first === second)
    r.record("equal", first == second)
}
