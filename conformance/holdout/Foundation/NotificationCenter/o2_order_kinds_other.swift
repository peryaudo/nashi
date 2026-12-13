// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_o2_order_kinds_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let sender = NSObject()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.o2_order_kinds_other.A")
    var tokens: [any NSObjectProtocol] = []
    for round in 1...2 {
        tokens.append(center.addObserver(forName: a, object: sender, queue: nil) { _ in log.items.append("A-o-\(round)") })
        tokens.append(center.addObserver(forName: nil, object: sender, queue: nil) { _ in log.items.append("nil-o-\(round)") })
        tokens.append(center.addObserver(forName: a, object: nil, queue: nil) { _ in log.items.append("A-nil-\(round)") })
        tokens.append(center.addObserver(forName: nil, object: nil, queue: nil) { _ in log.items.append("nil-nil-\(round)") })
    }
    center.post(name: a, object: sender)
    r.record("log", log.items)
    for token in tokens { center.removeObserver(token) }
}
