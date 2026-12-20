// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNNotification_request(_ r: Recorder) {
    let reference = { (value: UserNotifications.UNNotification) -> UserNotifications.UNNotificationRequest in value.request }
    _ = reference
    r.record("compiles", true)
}
