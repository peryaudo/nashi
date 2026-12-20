// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNAuthorizationOptions_alert(_ r: Recorder) {
    let reference = { UserNotifications.UNAuthorizationOptions.alert }
    _ = reference
    r.record("compiles", true)
}
