// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

private final class InventoryDidReceiveDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping @Sendable () -> Void) {}
}

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_UNUserNotificationCenterDelegate_didReceive(_ r: Recorder) {
    let _: (any UNUserNotificationCenterDelegate).Type = (any UNUserNotificationCenterDelegate).self
    let _: InventoryDidReceiveDelegate.Type = InventoryDidReceiveDelegate.self
    let reference = { (delegate: any UNUserNotificationCenterDelegate) in
        let _: ((UNUserNotificationCenter, UNNotificationResponse, @escaping @Sendable () -> Void) -> Void)? =
            delegate.userNotificationCenter(_:didReceive:withCompletionHandler:)
    }
    _ = reference
    r.record("compiles", true)
}
