// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?) {}
}

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenterDelegate_openSettingsFor(_ r: Recorder) {
    let _: ExampleDelegate.Type = ExampleDelegate.self
    let _: (any UNUserNotificationCenterDelegate, UNUserNotificationCenter, UNNotification?) -> Void = { delegate, center, value in
        _ = delegate.userNotificationCenter?(center, openSettingsFor: value)
    }
    r.record("compiles", true)
}
