// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_add(_ r: Recorder) {
    let _: (UNUserNotificationCenter, UNNotificationRequest) async throws -> Void = { center, request in
        try await center.add(request)
    }
    r.record("compiles", true)
}
