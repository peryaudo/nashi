// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_providesAppNotificationSettings(_ r: Recorder) {
    let _: (UNNotificationSettings) -> Bool = { $0.providesAppNotificationSettings }
    r.record("compiles", true)
}
