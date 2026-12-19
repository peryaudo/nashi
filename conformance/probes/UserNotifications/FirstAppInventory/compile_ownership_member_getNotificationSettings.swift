// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_getNotificationSettings(_ r: Recorder) {
    let reference = { (center: UserNotifications.UNUserNotificationCenter) in
        center.getNotificationSettings { _ in }
    }
    _ = reference
    r.record("compiles", true)
}
