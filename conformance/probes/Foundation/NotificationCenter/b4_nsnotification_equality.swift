// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b4_nsnotification_equality(_ r: Recorder) {
    let a = Notification.Name("probe.NotificationCenter.b4_nsnotification_equality.A")
    let b = Notification.Name("probe.NotificationCenter.b4_nsnotification_equality.B")
    let o1 = NSObject()
    let o2 = NSObject()
    let single = NSNotification(name: a, object: o1, userInfo: nil)
    let pairs: [(String, NSNotification, NSNotification)] = [
        ("itself", single, single),
        ("same_fields_no_userInfo", NSNotification(name: a, object: o1, userInfo: nil), NSNotification(name: a, object: o1, userInfo: nil)),
        ("equal_userInfo", NSNotification(name: a, object: o1, userInfo: ["k": 1]), NSNotification(name: a, object: o1, userInfo: ["k": 1])),
        ("different_names", NSNotification(name: a, object: o1, userInfo: nil), NSNotification(name: b, object: o1, userInfo: nil)),
        ("different_objects", NSNotification(name: a, object: o1, userInfo: nil), NSNotification(name: a, object: o2, userInfo: nil)),
        ("different_values", NSNotification(name: a, object: o1, userInfo: ["k": 1]), NSNotification(name: a, object: o1, userInfo: ["k": 2])),
        ("nil_empty", NSNotification(name: a, object: o1, userInfo: nil), NSNotification(name: a, object: o1, userInfo: [:])),
    ]
    for (key, left, right) in pairs {
        r.record(key, ["isEqual": left.isEqual(right), "eq": left == right])
    }
}
