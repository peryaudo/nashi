// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b6_description_contains(_ r: Recorder) {
    let plain = NSNotification(name: Notification.Name("n1"), object: nil, userInfo: nil)
    let withInfo = NSNotification(name: Notification.Name("n1"), object: nil, userInfo: ["probeUserInfoKeyQ7": 1])
    r.record("plain_contains_name", plain.description.contains("n1"))
    r.record("with_userInfo_contains_name", withInfo.description.contains("n1"))
    r.record("plain_contains_key", plain.description.contains("probeUserInfoKeyQ7"))
    r.record("with_userInfo_contains_key", withInfo.description.contains("probeUserInfoKeyQ7"))
}
