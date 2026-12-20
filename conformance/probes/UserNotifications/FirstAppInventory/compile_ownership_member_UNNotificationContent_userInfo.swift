// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNNotificationContent_userInfo(_ r: Recorder) {
    let reference = { (content: UserNotifications.UNNotificationContent) in content.userInfo }
    _ = reference
    r.record("compiles", true)
}
