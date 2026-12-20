// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_setBadgeCount(_ r: Recorder) {
    let _: (UNUserNotificationCenter, Int) async throws -> Void = { center, count in
        try await center.setBadgeCount(count)
    }
    r.record("compiles", true)
}
