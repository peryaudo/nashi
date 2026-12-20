// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_type_UNNotificationContent(_ r: Recorder) {
    let _: UNNotificationContent.Type = UNNotificationContent.self
    r.record("compiles", true)
}
