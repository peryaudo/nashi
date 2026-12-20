// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenter_current(_ r: Recorder) {
    let _: () -> UNUserNotificationCenter = UNUserNotificationCenter.current
    r.record("compiles", true)
}
