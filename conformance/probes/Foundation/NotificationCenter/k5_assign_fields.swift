// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k5_assign_fields(_ r: Recorder) {
    let sender = NSObject()
    var note = Notification(name: Notification.Name("probe.NotificationCenter.k5_assign_fields.A"))
    note.name = Notification.Name("probe.NotificationCenter.k5_assign_fields.B")
    note.object = sender
    note.userInfo = ["k": 1]
    r.record("name", note.name.rawValue)
    r.record("object_identical", note.object.map { ($0 as AnyObject) === sender } ?? false)
    r.record("userInfo_count", note.userInfo?.count ?? -1)
    r.record("userInfo_k", note.userInfo?["k"] as? Int ?? -1)
}
