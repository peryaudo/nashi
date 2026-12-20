// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenter_requestAuthorization_options(_ r: Recorder) {
    let _: (UNUserNotificationCenter, UNAuthorizationOptions) async throws -> Bool = { center, options in
        try await center.requestAuthorization(options: options)
    }
    let _: (UNUserNotificationCenter) async throws -> Bool = { center in
        try await center.requestAuthorization()
    }
    r.record("compiles", true)
}
