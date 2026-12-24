// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationDismissActionIdentifier(_ r: Recorder) {
    let _: () -> String = { UNNotificationDismissActionIdentifier }
    r.record("compiles", true)
}
