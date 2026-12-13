// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_o1_order_seven_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.o1_order_seven_other.A")
    var tokens: [any NSObjectProtocol] = []
    for tag in 1...7 {
        tokens.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in log.items.append("t\(tag)") })
    }
    center.post(name: name, object: nil)
    r.record("first_post", log.items)
    log.items = []
    center.post(name: name, object: nil)
    r.record("second_post", log.items)
    for token in tokens { center.removeObserver(token) }
}
