// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r4_remove_specific_registration(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let o = NSObject()
    let o2 = NSObject()
    let a = Notification.Name("probe.NotificationCenter.r4_remove_specific_registration.A")
    let b = Notification.Name("probe.NotificationCenter.r4_remove_specific_registration.B")
    let cases: [(String, Notification.Name?, NSObject?)] = [
        ("A_o", a, o), ("A_nil", a, nil), ("nil_o", nil, o), ("nil_nil", nil, nil),
        ("B_o", b, o), ("A_o2", a, o2), ("B_nil", b, nil),
    ]
    for (key, name, object) in cases {
        let log = Log()
        let center = NotificationCenter()
        let token = center.addObserver(forName: a, object: o, queue: nil) { _ in log.calls += 1 }
        center.removeObserver(token, name: name, object: object)
        center.post(name: a, object: o)
        r.record("remove_" + key, log.calls)
        center.removeObserver(token)
    }
}
