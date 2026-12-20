// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UNNotificationSettings? = { UNNotificationSettings(coder: $0) }
    r.record("compiles", true)
}
