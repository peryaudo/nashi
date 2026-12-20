// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class InventoryWillPresentDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void) {}
}

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenterDelegate_willPresent(_ r: Recorder) {
    let _: (any UNUserNotificationCenterDelegate).Type = (any UNUserNotificationCenterDelegate).self
    let _: InventoryWillPresentDelegate.Type = InventoryWillPresentDelegate.self
    let reference = { (delegate: any UNUserNotificationCenterDelegate) in
        let _: ((UNUserNotificationCenter, UNNotification, @escaping @Sendable (UNNotificationPresentationOptions) -> Void) -> Void)? =
            delegate.userNotificationCenter(_:willPresent:withCompletionHandler:)
    }
    _ = reference
    r.record("compiles", true)
}
