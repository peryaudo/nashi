// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_o5_many(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [Int] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.o5_many.A")
    var tokens: [any NSObjectProtocol] = []
    for tag in 0..<200 {
        tokens.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in log.items.append(tag) })
    }
    center.post(name: name, object: nil)
    r.record("calls", log.items.count)
    r.record("registration_order", log.items == Array(0..<200))
    r.record("reverse_order", log.items == Array((0..<200).reversed()))
    r.record("distinct", Set(log.items).count)
    for token in tokens { center.removeObserver(token) }
}
