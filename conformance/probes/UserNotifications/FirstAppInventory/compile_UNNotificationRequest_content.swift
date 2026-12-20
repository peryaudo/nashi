// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationRequest_content(_ r: Recorder) {
    let _: (UNNotificationRequest) -> UNNotificationContent = { value in value.content }
    r.record("compiles", true)
}
