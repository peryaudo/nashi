// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_copy_with(_ r: Recorder) {
    let _: (UNNotificationSettings, NSZone?) -> Any = { $0.copy(with: $1) }
    let _: (UNNotificationSettings) -> Any = { $0.copy(with: nil) }
    r.record("compiles", true)
}
