// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_action_identifier_strings(_ r: Recorder) {
    r.record("default", UNNotificationDefaultActionIdentifier)
    r.record("dismiss", UNNotificationDismissActionIdentifier)
}
