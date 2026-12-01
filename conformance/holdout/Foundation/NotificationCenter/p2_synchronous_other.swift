// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p2_synchronous_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p2_synchronous_other.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.items.append("block") }
    log.items.append("before")
    center.post(Notification(name: name, object: nil, userInfo: ["k": 1]))
    log.items.append("after")
    r.record("log", log.items)
    center.removeObserver(token)
}
