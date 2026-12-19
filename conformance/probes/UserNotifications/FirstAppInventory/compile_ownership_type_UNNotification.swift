// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_type_UNNotification(_ r: Recorder) {
    _ = UserNotifications.UNNotification.self
    r.record("compiles", true)
}
