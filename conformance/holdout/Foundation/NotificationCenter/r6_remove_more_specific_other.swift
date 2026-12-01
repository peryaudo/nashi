// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r6_remove_more_specific_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let o = NSObject()
    let o2 = NSObject()
    let a = Notification.Name("probe.NotificationCenter.r6_remove_more_specific_other.A")
    let b = Notification.Name("probe.NotificationCenter.r6_remove_more_specific_other.B")
    func counts(_ center: NotificationCenter, _ log: Log, _ posts: [(Notification.Name, NSObject)]) -> [Int] {
        var result: [Int] = []
        for (name, object) in posts {
            let before = log.calls
            center.post(name: name, object: object)
            result.append(log.calls - before)
        }
        return result
    }
    do {
        let log = Log()
        let center = NotificationCenter()
        let token = center.addObserver(forName: a, object: nil, queue: nil) { _ in log.calls += 1 }
        center.removeObserver(token, name: a, object: o2)
        r.record("name_only_registration_A_o2_A_o", counts(center, log, [(a, o2), (a, o)]))
        center.removeObserver(token)
    }
    do {
        let log = Log()
        let center = NotificationCenter()
        let token = center.addObserver(forName: nil, object: o2, queue: nil) { _ in log.calls += 1 }
        center.removeObserver(token, name: b, object: o2)
        r.record("object_only_registration_B_o2_B_o_A_o2", counts(center, log, [(b, o2), (b, o), (a, o2)]))
        center.removeObserver(token)
    }
}
