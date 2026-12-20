// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_UNNotificationSettings_showPreviewsSetting(_ r: Recorder) {
    let _: (UNNotificationSettings) -> UNShowPreviewsSetting = { $0.showPreviewsSetting }
    r.record("compiles", true)
}
