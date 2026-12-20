// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_alternate_receiver_reference(_ r: Recorder) {
    let first = UNUserNotificationCenter.current()
    let second = UNUserNotificationCenter.current()
    let third = UNUserNotificationCenter.current()
    r.record("identical", first === third && second === third)
    r.record("equal", first == third && second == third)
}
