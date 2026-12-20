// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenter_getNotificationSettings(_ r: Recorder) {
    func check(_ center: UNUserNotificationCenter, _ handler: @escaping @Sendable (UNNotificationSettings) -> Void) {
        center.getNotificationSettings(completionHandler: handler)
    }
    _ = check
    r.record("compiles", true)
}
