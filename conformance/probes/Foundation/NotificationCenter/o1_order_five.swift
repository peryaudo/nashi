// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_o1_order_five(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.o1_order_five.A")
    var tokens: [any NSObjectProtocol] = []
    for tag in 1...5 {
        tokens.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in log.items.append("\(tag)") })
    }
    center.post(name: name, object: nil)
    r.record("first_post", log.items)
    log.items = []
    center.post(name: name, object: nil)
    r.record("second_post", log.items)
    for token in tokens { center.removeObserver(token) }
}
