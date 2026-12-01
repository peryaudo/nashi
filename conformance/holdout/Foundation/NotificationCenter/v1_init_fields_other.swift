// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_v1_init_fields_other(_ r: Recorder) {
    let sender = NSMutableString(string: "t")
    let name = Notification.Name("probe.NotificationCenter.v1_init_fields_other.A")
    let plain = Notification(name: name)
    r.record("plain_name", plain.name.rawValue)
    r.record("plain_object_nil", plain.object == nil)
    r.record("plain_userInfo_nil", plain.userInfo == nil)
    let full = Notification(name: name, object: sender, userInfo: ["k": "w", 1: 2])
    r.record("full_object_identical", full.object.map { ($0 as AnyObject) === sender } ?? false)
    r.record("full_userInfo_count", full.userInfo?.count ?? -1)
    r.record("full_userInfo_k", full.userInfo?["k"] as? String ?? "<none>")
}
