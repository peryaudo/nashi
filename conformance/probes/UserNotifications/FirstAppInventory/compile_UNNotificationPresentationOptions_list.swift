// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationPresentationOptions_list(_ r: Recorder) {
    let _: () -> UNNotificationPresentationOptions = { UNNotificationPresentationOptions.list }
    r.record("compiles", true)
}
