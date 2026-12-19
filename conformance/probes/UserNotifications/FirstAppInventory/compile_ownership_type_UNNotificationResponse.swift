// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_type_UNNotificationResponse(_ r: Recorder) {
    _ = UserNotifications.UNNotificationResponse.self
    r.record("compiles", true)
}
