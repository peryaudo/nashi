// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_type_UNNotificationCategory(_ r: Recorder) {
    let _: UNNotificationCategory.Type = UNNotificationCategory.self
    r.record("compiles", true)
}
