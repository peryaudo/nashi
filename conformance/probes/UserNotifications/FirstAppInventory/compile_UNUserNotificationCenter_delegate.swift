// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenter_delegate(_ r: Recorder) {
    let _: (UNUserNotificationCenter) -> (any UNUserNotificationCenterDelegate)? = { center in center.delegate }
    let _: (UNUserNotificationCenter, (any UNUserNotificationCenterDelegate)?) -> Void = { center, delegate in
        center.delegate = delegate
    }
    r.record("compiles", true)
}
