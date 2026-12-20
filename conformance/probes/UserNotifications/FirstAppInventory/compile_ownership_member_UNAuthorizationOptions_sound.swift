// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNAuthorizationOptions_sound(_ r: Recorder) {
    let reference = { UserNotifications.UNAuthorizationOptions.sound }
    _ = reference
    r.record("compiles", true)
}
