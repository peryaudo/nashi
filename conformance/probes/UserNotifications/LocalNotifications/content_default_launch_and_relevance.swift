// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_default_launch_and_relevance(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    r.record("launchImageName", content.launchImageName)
    r.record("relevanceScore", content.relevanceScore)
}
