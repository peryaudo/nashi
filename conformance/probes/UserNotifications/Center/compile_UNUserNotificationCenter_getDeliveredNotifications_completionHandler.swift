// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_getDeliveredNotifications_completionHandler(_ r: Recorder) {
    func check(_ center: UNUserNotificationCenter, _ handler: @escaping @Sendable ([UNNotification]) -> Void) {
        center.getDeliveredNotifications(completionHandler: handler)
    }
    _ = check
    r.record("compiles", true)
}
