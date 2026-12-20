// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNUserNotificationCenter_delegate(_ r: Recorder) {
    let reference = { (center: UserNotifications.UNUserNotificationCenter) in center.delegate }
    let current = { UserNotifications.UNUserNotificationCenter.current().delegate }
    _ = (reference, current)
    r.record("compiles", true)
}
