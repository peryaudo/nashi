// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_type_UNNotificationRequest(_ r: Recorder) {
    let _: UNNotificationRequest.Type = UNNotificationRequest.self
    r.record("compiles", true)
}
