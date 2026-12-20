// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {}
}

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenterDelegate_didReceive_async(_ r: Recorder) {
    let _: ExampleDelegate.Type = ExampleDelegate.self
    let _: (any UNUserNotificationCenterDelegate, UNUserNotificationCenter, UNNotificationResponse) async -> Void = { delegate, center, value in
        _ = await delegate.userNotificationCenter?(center, didReceive: value)
    }
    r.record("compiles", true)
}
