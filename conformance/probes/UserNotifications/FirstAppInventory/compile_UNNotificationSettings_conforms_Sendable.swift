// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationSettings_conforms_Sendable(_ r: Recorder) {
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNNotificationSettings.self)
    r.record("compiles", true)
}
