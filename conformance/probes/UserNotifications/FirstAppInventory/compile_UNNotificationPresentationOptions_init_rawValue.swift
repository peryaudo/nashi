// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationPresentationOptions_init_rawValue(_ r: Recorder) {
    let _: (UInt) -> UNNotificationPresentationOptions = UNNotificationPresentationOptions.init(rawValue:)
    r.record("compiles", true)
}
