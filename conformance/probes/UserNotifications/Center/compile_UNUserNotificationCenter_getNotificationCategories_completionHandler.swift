// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_getNotificationCategories_completionHandler(_ r: Recorder) {
    func check(_ center: UNUserNotificationCenter, _ handler: @escaping @Sendable (Set<UNNotificationCategory>) -> Void) {
        center.getNotificationCategories(completionHandler: handler)
    }
    _ = check
    r.record("compiles", true)
}
