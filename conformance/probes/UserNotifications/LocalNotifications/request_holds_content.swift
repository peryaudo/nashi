// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_request_holds_content(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.title = "held"
    let request = UNNotificationRequest(identifier: "holder", content: content, trigger: nil)
    r.record("identifier", request.identifier)
    r.record("triggerIsNil", request.trigger == nil)
    r.record("sameObject", request.content === content)
    r.record("isMutableClass", request.content is UNMutableNotificationContent)
    r.record("equalContent", request.content == content)
}
