// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_freshly_built_payload_fields(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.userInfo = [:]
    r.record("texts", [content.title.count, content.subtitle.count, content.body.count])
    r.record("absent", [content.badge == nil, content.sound == nil, content.targetContentIdentifier == nil])
    r.record("launch", content.launchImageName.count)
    r.record("score", content.relevanceScore)
}
