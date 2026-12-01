// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b6_copy(_ r: Recorder) {
    let sender = NSObject()
    let original = NSNotification(name: Notification.Name("probe.NotificationCenter.b6_copy.A"), object: sender, userInfo: ["k": 1])
    let copied = original.copy()
    r.record("identical", (copied as AnyObject) === original)
    r.record("isEqual", original.isEqual(copied))
    if let copy = copied as? NSNotification {
        r.record("name", copy.name.rawValue)
        r.record("object_identical", copy.object.map { ($0 as AnyObject) === sender } ?? false)
        r.record("userInfo_count", copy.userInfo?.count ?? -1)
    } else {
        r.record("is_NSNotification", false)
    }
}
