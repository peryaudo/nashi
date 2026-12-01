// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p13_changed_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var a = 0
        var b = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let nameA = Notification.Name("probe.NotificationCenter.p13_changed_other.A")
    let nameB = Notification.Name("probe.NotificationCenter.p13_changed_other.B")
    let tokenA = center.addObserver(forName: nameA, object: nil, queue: nil) { _ in log.a += 1 }
    let tokenB = center.addObserver(forName: nameB, object: nil, queue: nil) { _ in log.b += 1 }
    var note = Notification(name: nameB, object: nil, userInfo: ["k": 1])
    note.name = nameA
    center.post(note)
    r.record("after_one_post", [log.a, log.b])
    center.post(note)
    r.record("after_two_posts", [log.a, log.b])
    center.removeObserver(tokenA)
    center.removeObserver(tokenB)
}
