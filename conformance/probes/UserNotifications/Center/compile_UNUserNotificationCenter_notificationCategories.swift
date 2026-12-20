// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_notificationCategories(_ r: Recorder) {
    let _: (UNUserNotificationCenter) async -> Set<UNNotificationCategory> = { center in
        await center.notificationCategories()
    }
    r.record("compiles", true)
}
