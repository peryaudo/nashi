// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_add_withCompletionHandler(_ r: Recorder) {
    func check(_ center: UNUserNotificationCenter, _ request: UNNotificationRequest, _ handler: @escaping @Sendable ((any Error)?) -> Void) {
        center.add(request, withCompletionHandler: handler)
        center.add(request)
    }
    _ = check
    r.record("compiles", true)
}
