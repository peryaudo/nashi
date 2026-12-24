// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_layered_payload_dictionary_lookup(_ r: Recorder) {
    let content = UNMutableNotificationContent()
    content.userInfo = ["outer": ["middle": [["inner": 7]]], "switches": [false, true], "blob": Data(), "when": Date(timeIntervalSinceReferenceDate: 0.5), "half": 0.5, "no": false, "minus": -9]
    let outer = content.userInfo["outer"] as? [String: Any]
    r.record("inner", (outer?["middle"] as? [[String: Int]])?.first?["inner"])
    r.record("switches", content.userInfo["switches"] as? [Bool])
    r.record("blobCount", (content.userInfo["blob"] as? Data)?.count)
    r.record("when", (content.userInfo["when"] as? Date)?.timeIntervalSinceReferenceDate)
    r.record("half", content.userInfo["half"] as? Double)
    r.record("no", content.userInfo["no"] as? Bool)
    r.record("minus", content.userInfo["minus"] as? Int)
}
