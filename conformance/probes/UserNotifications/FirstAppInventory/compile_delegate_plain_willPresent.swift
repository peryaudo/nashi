// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class InventoryPlainWillPresentDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {}
}

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_delegate_plain_willPresent(_ r: Recorder) {
    func requireDelegate<T: UNUserNotificationCenterDelegate>(_: T.Type) {}
    requireDelegate(InventoryPlainWillPresentDelegate.self)
    r.record("compiles", true)
}
