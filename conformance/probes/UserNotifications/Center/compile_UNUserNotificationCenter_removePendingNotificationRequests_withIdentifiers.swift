// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_removePendingNotificationRequests_withIdentifiers(_ r: Recorder) {
    let _: (UNUserNotificationCenter, [String]) -> Void = { center, ids in
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
    r.record("compiles", true)
}
