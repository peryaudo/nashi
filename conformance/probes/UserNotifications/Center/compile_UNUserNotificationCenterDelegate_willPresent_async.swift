// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class ExampleDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { return [] }
}

private nonisolated func check(_ delegate: any UNUserNotificationCenterDelegate, _ center: UNUserNotificationCenter, _ value: UNNotification) async -> UNNotificationPresentationOptions? {
    return await delegate.userNotificationCenter?(center, willPresent: value)
}

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenterDelegate_willPresent_async(_ r: Recorder) {
    let _: ExampleDelegate.Type = ExampleDelegate.self
    let _: (any UNUserNotificationCenterDelegate, UNUserNotificationCenter, UNNotification) async -> UNNotificationPresentationOptions? = check
    r.record("compiles", true)
}
