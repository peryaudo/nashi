// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r4_remove_specific_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let o = NSObject()
    let o2 = NSObject()
    let a = Notification.Name("probe.NotificationCenter.r4_remove_specific_other.A")
    let b = Notification.Name("probe.NotificationCenter.r4_remove_specific_other.B")
    let cases: [(String, Notification.Name?, NSObject?)] = [
        ("B_o2", b, o2), ("B_nil", b, nil), ("nil_o2", nil, o2), ("nil_nil", nil, nil),
        ("A_o2", a, o2), ("B_o", b, o), ("A_nil", a, nil),
    ]
    for (key, name, object) in cases {
        let log = Log()
        let center = NotificationCenter()
        let token = center.addObserver(forName: b, object: o2, queue: nil) { _ in log.calls += 1 }
        center.removeObserver(token, name: name, object: object)
        center.post(name: b, object: o2)
        r.record("remove_" + key, log.calls)
        center.removeObserver(token)
    }
}
