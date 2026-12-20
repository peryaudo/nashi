// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_UNNotificationRequest_content(_ r: Recorder) {
    let reference = { (request: UserNotifications.UNNotificationRequest) in request.content }
    _ = reference
    r.record("compiles", true)
}
