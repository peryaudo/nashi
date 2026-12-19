// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_type_UNUserNotificationCenterDelegate(_ r: Recorder) {
    _ = (any UserNotifications.UNUserNotificationCenterDelegate).self
    r.record("compiles", true)
}
