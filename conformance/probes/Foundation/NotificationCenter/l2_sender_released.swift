// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l2_sender_released(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.l2_sender_released.A")
    weak var weakSender: NSObject?
    var token: (any NSObjectProtocol)?
    // Made while the registered sender is still alive, so the two never share an address.
    let fresh = NSObject()
    do {
        let sender = NSObject()
        weakSender = sender
        token = center.addObserver(forName: name, object: sender, queue: nil) { _ in log.calls += 1 }
    }
    r.record("sender_released", weakSender == nil)
    center.post(name: name, object: fresh)
    r.record("calls_new_object", log.calls)
    let before = log.calls
    center.post(name: name, object: nil)
    r.record("calls_nil_object", log.calls - before)
    if let token { center.removeObserver(token) }
}
