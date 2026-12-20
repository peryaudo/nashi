// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSetting_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UNNotificationSetting? = { UNNotificationSetting(rawValue: $0) }
    r.record("compiles", true)
}
