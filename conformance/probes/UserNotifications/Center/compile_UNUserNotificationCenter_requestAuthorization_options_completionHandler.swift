// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_requestAuthorization_options_completionHandler(_ r: Recorder) {
    func check(_ center: UNUserNotificationCenter, _ options: UNAuthorizationOptions, _ handler: @escaping @Sendable (Bool, (any Error)?) -> Void) {
        center.requestAuthorization(options: options, completionHandler: handler)
        center.requestAuthorization(completionHandler: handler)
    }
    _ = check
    r.record("compiles", true)
}
