// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationPresentationOptions(_ r: Recorder) {
    let _: () -> UNNotificationPresentationOptions = { .badge }
    let _: () -> UNNotificationPresentationOptions = { .alert }
    r.record("compiles", true)
}
