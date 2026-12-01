// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r5_remove_from_wildcard_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let o = NSObject()
    let o2 = NSObject()
    let a = Notification.Name("probe.NotificationCenter.r5_remove_from_wildcard_other.A")
    let b = Notification.Name("probe.NotificationCenter.r5_remove_from_wildcard_other.B")
    let cases: [(String, Notification.Name?, NSObject?)] = [
        ("B_nil", b, nil), ("nil_o2", nil, o2), ("B_o2", b, o2), ("A_o2", a, o2),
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
