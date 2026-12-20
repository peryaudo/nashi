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
    let _: Selector = #selector(UNUserNotificationCenterDelegate.userNotificationCenter(_:didReceive:))
    let _: Selector = #selector(ExampleDelegate.userNotificationCenter(_:didReceive:))
    r.record("compiles", true)
}
