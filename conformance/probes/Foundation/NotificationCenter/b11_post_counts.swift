// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b11_post_counts(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var forName = 0
        var forOther = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.b11_post_counts.A")
    let other = Notification.Name("probe.NotificationCenter.b11_post_counts.B")
    let t1 = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.forName += 1 }
    let t2 = center.addObserver(forName: other, object: nil, queue: nil) { _ in log.forOther += 1 }
    let ns = NSNotification(name: name, object: nil, userInfo: ["k": 1])
    center.post(ns as Notification)
    r.record("block_for_name", log.forName)
    r.record("block_for_other", log.forOther)
    center.removeObserver(t1)
    center.removeObserver(t2)
}
