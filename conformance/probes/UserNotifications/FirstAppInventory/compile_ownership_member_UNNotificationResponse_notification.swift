// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNNotificationResponse_notification(_ r: Recorder) {
    let reference = { (value: UserNotifications.UNNotificationResponse) -> UserNotifications.UNNotification in value.notification }
    _ = reference
    r.record("compiles", true)
}
