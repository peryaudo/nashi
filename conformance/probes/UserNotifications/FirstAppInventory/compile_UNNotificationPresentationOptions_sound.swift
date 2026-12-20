// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationPresentationOptions_sound(_ r: Recorder) {
    let _: () -> UNNotificationPresentationOptions = { UNNotificationPresentationOptions.sound }
    r.record("compiles", true)
}
