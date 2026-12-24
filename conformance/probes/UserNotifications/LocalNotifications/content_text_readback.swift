// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_text_readback(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.title = "  Water the plants  "
    content.subtitle = ""
    content.body = "first line\nsecond \u{00e9} \u{1f331}"
    r.record("title", content.title)
    r.record("subtitle", content.subtitle)
    r.record("body", content.body)
}
