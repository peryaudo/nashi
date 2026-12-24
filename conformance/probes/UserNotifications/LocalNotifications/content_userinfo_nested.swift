// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_content_userinfo_nested(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.userInfo = ["list": [1, 2, 3], "map": ["inner": "value", "deeper": [["leaf": "x"]]], 4: "number key"]
    r.record("count", content.userInfo.count)
    r.record("list", content.userInfo["list"] as? [Int])
    let map = content.userInfo["map"] as? [String: Any]
    r.record("inner", map?["inner"] as? String)
    r.record("leaf", (map?["deeper"] as? [[String: String]])?.first?["leaf"])
    r.record("numberKey", content.userInfo[4] as? String)
}
