// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b5_nsnotification_hash(_ r: Recorder) {
    let a = Notification.Name("probe.NotificationCenter.b5_nsnotification_hash.A")
    let o1 = NSObject()
    let single = NSNotification(name: a, object: o1, userInfo: nil)
    let pairs: [(String, NSNotification, NSNotification)] = [
        ("itself", single, single),
        ("same_fields_no_userInfo", NSNotification(name: a, object: o1, userInfo: nil), NSNotification(name: a, object: o1, userInfo: nil)),
        ("equal_userInfo", NSNotification(name: a, object: o1, userInfo: ["k": 1]), NSNotification(name: a, object: o1, userInfo: ["k": 1])),
        ("nil_empty", NSNotification(name: a, object: o1, userInfo: nil), NSNotification(name: a, object: o1, userInfo: [:])),
    ]
    // Each value: [isEqual, hash equal, hashValue equal].
    for (key, left, right) in pairs {
        r.record(key, [left.isEqual(right), left.hash == right.hash, left.hashValue == right.hashValue])
    }
}
