// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_percent_escapes(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.title = "100%% done %d"
    content.subtitle = "%@ and %%"
    content.body = "50%% of %s %5.2f"
    r.record("title", content.title)
    r.record("subtitle", content.subtitle)
    r.record("body", content.body)
}
