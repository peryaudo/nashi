// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_pendingNotificationRequests(_ r: Recorder) {
    let _: (UNUserNotificationCenter) async -> [UNNotificationRequest] = { center in
        await center.pendingNotificationRequests()
    }
    r.record("compiles", true)
}
