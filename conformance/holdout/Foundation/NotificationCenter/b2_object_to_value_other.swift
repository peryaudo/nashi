// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b2_object_to_value_other(_ r: Recorder) {
    let sender = NSMutableArray()
    let name = Notification.Name("probe.NotificationCenter.b2_object_to_value_other.A")
    let full = NSNotification(name: name, object: sender, userInfo: ["k": "x", 5: 6]) as Notification
    r.record("full_name", full.name.rawValue)
    r.record("full_object_identical", full.object.map { ($0 as AnyObject) === sender } ?? false)
    r.record("full_userInfo_count", full.userInfo?.count ?? -1)
    r.record("full_userInfo_k", full.userInfo?["k"] as? String ?? "<none>")
    let plain = NSNotification(name: name, object: nil, userInfo: nil) as Notification
    r.record("plain_name", plain.name.rawValue)
    r.record("plain_object_nil", plain.object == nil)
    r.record("plain_userInfo_nil", plain.userInfo == nil)
}
