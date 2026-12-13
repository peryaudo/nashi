// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_o4_order_after_removal_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.o4_order_after_removal_other.A")
    var tokens: [any NSObjectProtocol] = []
    for tag in 1...5 {
        tokens.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in log.items.append("\(tag)") })
    }
    center.removeObserver(tokens[0])
    center.removeObserver(tokens[4])
    tokens.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in log.items.append("6") })
    center.post(name: name, object: nil)
    r.record("log", log.items)
    for token in tokens { center.removeObserver(token) }
}
