// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_userinfo_scalar_types(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.userInfo = ["whole": 42, "flag": true, "ratio": 2.5, "bytes": Data([1, 2, 250]), "moment": Date(timeIntervalSince1970: 1_000_000)]
    r.record("whole", content.userInfo["whole"] as? Int)
    r.record("flag", content.userInfo["flag"] as? Bool)
    r.record("ratio", content.userInfo["ratio"] as? Double)
    r.record("bytes", (content.userInfo["bytes"] as? Data)?.base64EncodedString())
    r.record("moment", (content.userInfo["moment"] as? Date)?.timeIntervalSince1970)
}
