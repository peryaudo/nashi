// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_deliveredNotifications(_ r: Recorder) {
    let _: (UNUserNotificationCenter) async -> [UNNotification] = { center in
        await center.deliveredNotifications()
    }
    r.record("compiles", true)
}
