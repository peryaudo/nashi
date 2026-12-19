// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_notificationSettings(_ r: Recorder) {
    let reference = { (center: UserNotifications.UNUserNotificationCenter) async in
        await center.notificationSettings()
    }
    _ = reference
    r.record("compiles", true)
}
