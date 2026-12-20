// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNAuthorizationOptions_alert(_ r: Recorder) {
    let _: () -> UNAuthorizationOptions = { UNAuthorizationOptions.alert }
    r.record("compiles", true)
}
