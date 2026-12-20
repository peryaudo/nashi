// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNNotificationSettings_authorizationStatus(_ r: Recorder) {
    let _: (UNNotificationSettings) -> UNAuthorizationStatus = { value in value.authorizationStatus }
    r.record("compiles", true)
}
