// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r5_remove_from_wildcard(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let o = NSObject()
    let o2 = NSObject()
    let a = Notification.Name("probe.NotificationCenter.r5_remove_from_wildcard.A")
    let b = Notification.Name("probe.NotificationCenter.r5_remove_from_wildcard.B")
    let cases: [(String, Notification.Name?, NSObject?)] = [
        ("A_nil", a, nil), ("nil_o", nil, o), ("A_o", a, o), ("nil_nil", nil, nil),
    ]
    for (key, name, object) in cases {
        let log = Log()
        let center = NotificationCenter()
        let token = center.addObserver(forName: nil, object: nil, queue: nil) { _ in log.calls += 1 }
        center.removeObserver(token, name: name, object: object)
        center.post(name: a, object: o)
        let first = log.calls
        center.post(name: b, object: o2)
        r.record("remove_" + key, [first, log.calls - first])
        center.removeObserver(token)
    }
}
