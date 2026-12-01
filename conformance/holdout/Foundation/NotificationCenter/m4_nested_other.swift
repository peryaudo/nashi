// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m4_nested_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.m4_nested_other.A")
    let b = Notification.Name("probe.NotificationCenter.m4_nested_other.B")
    let tokenX = center.addObserver(forName: a, object: nil, queue: nil) { _ in
        log.items.append("A-begin")
        center.post(name: b, object: nil, userInfo: ["k": 1])
        log.items.append("A-middle")
        center.post(name: b, object: nil)
        log.items.append("A-end")
    }
    let tokenY = center.addObserver(forName: b, object: nil, queue: nil) { _ in log.items.append("B") }
    center.post(name: a, object: nil)
    r.record("log", log.items)
    center.removeObserver(tokenX)
    center.removeObserver(tokenY)
}
