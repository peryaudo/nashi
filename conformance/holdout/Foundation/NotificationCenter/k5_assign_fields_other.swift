// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k5_assign_fields_other(_ r: Recorder) {
    let sender = NSMutableArray()
    var note = Notification(name: Notification.Name("probe.NotificationCenter.k5_assign_fields_other.A"))
    note.name = Notification.Name("probe.NotificationCenter.k5_assign_fields_other.B")
    note.object = sender
    note.userInfo = ["k": 5, "m": 6]
    r.record("name", note.name.rawValue)
    r.record("object_identical", note.object.map { ($0 as AnyObject) === sender } ?? false)
    r.record("userInfo_count", note.userInfo?.count ?? -1)
    r.record("userInfo_m", note.userInfo?["m"] as? Int ?? -1)
}
