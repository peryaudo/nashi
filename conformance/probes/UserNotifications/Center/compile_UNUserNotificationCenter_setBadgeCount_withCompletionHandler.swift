// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_setBadgeCount_withCompletionHandler(_ r: Recorder) {
    func check(_ center: UNUserNotificationCenter, _ count: Int, _ handler: @escaping @Sendable ((any Error)?) -> Void) {
        center.setBadgeCount(count, withCompletionHandler: handler)
        center.setBadgeCount(count)
    }
    _ = check
    r.record("compiles", true)
}
