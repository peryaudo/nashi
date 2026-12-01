// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p6_identity_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    final class Thing {}
    let log = Log()
    let s1 = NSMutableArray(array: [1, 2])
    let s2 = NSMutableArray(array: [1, 2])
    let thing = Thing()
    r.record("isEqual", s1.isEqual(s2))
    r.record("identical", s1 === s2)
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p6_identity_other.A")
    let token = center.addObserver(forName: name, object: s1, queue: nil) { _ in log.calls += 1 }
    var counts: [Int] = []
    for object in [s1, s2, thing] as [AnyObject] {
        let before = log.calls
        center.post(name: name, object: object)
        counts.append(log.calls - before)
    }
    r.record("calls_s1_s2_other", counts)
    center.removeObserver(token)
}
