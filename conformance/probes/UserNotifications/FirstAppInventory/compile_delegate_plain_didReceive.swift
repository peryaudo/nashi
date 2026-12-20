// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class InventoryPlainDidReceiveDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {}
}

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_delegate_plain_didReceive(_ r: Recorder) {
    func requireDelegate<T: UNUserNotificationCenterDelegate>(_: T.Type) {}
    requireDelegate(InventoryPlainDidReceiveDelegate.self)
    r.record("compiles", true)
}
