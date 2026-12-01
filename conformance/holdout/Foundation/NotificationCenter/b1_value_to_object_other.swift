// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b1_value_to_object_other(_ r: Recorder) {
    let sender = NSMutableString(string: "b")
    let name = Notification.Name("probe.NotificationCenter.b1_value_to_object_other.A")
    let full = Notification(name: name, object: sender, userInfo: ["k": "w", "z": 0]) as NSNotification
    r.record("full_name", full.name.rawValue)
    r.record("full_object_identical", full.object.map { ($0 as AnyObject) === sender } ?? false)
    r.record("full_userInfo_count", full.userInfo?.count ?? -1)
    r.record("full_userInfo_k", full.userInfo?["k"] as? String ?? "<none>")
    let plain = Notification(name: name) as NSNotification
    r.record("plain_object_nil", plain.object == nil)
    r.record("plain_userInfo_nil", plain.userInfo == nil)
}
