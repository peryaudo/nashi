// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_setNotificationCategories(_ r: Recorder) {
    let _: (UNUserNotificationCenter, Set<UNNotificationCategory>) -> Void = { center, categories in
        center.setNotificationCategories(categories)
    }
    r.record("compiles", true)
}
