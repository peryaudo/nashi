// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { return [] }
}

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenterDelegate_willPresent_async(_ r: Recorder) {
    let _: ExampleDelegate.Type = ExampleDelegate.self
    let _: Selector = #selector(UNUserNotificationCenterDelegate.userNotificationCenter(_:willPresent:))
    let _: Selector = #selector(ExampleDelegate.userNotificationCenter(_:willPresent:))
    r.record("compiles", true)
}
