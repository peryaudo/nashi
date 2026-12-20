// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenter_notificationSettings(_ r: Recorder) {
    let _: (UNUserNotificationCenter) async -> UNNotificationSettings = { center in
        await center.notificationSettings()
    }
    r.record("compiles", true)
}
