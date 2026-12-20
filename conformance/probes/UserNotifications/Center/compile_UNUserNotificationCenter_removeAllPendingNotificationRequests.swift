// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNUserNotificationCenter_removeAllPendingNotificationRequests(_ r: Recorder) {
    let _: (UNUserNotificationCenter) -> Void = { center in
        center.removeAllPendingNotificationRequests()
    }
    r.record("compiles", true)
}
