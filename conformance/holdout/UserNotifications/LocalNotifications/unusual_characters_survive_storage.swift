// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_unusual_characters_survive_storage(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.title = "%1$@ %% %%% 100%"
    content.body = "\t tab and \u{0} zero \u{1F469}\u{200D}\u{1F680}"
    content.badge = 12345
    r.record("title", content.title)
    r.record("body", content.body)
    r.record("badge", content.badge?.intValue)
}
