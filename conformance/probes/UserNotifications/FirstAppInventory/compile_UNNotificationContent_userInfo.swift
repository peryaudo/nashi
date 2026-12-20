// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationContent_userInfo(_ r: Recorder) {
    let _: (UNNotificationContent) -> [AnyHashable: Any] = { value in value.userInfo }
    r.record("compiles", true)
}
