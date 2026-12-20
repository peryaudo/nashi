// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenter_conforms_Sendable(_ r: Recorder) {
    func conforms<T>(_: T.Type) -> Bool { false }
    func conforms<T: Sendable>(_: T.Type) -> Bool { true }
    r.record("conforms", conforms(UNUserNotificationCenter.self))
}
