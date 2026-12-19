// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_ownership_member_requestAuthorization(_ r: Recorder) {
    let reference = { (center: UserNotifications.UNUserNotificationCenter) async throws in
        try await center.requestAuthorization(options: [.alert])
    }
    _ = reference
    r.record("compiles", true)
}
