// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l2_sender_released_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    final class Sender: NSObject {}
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.l2_sender_released_other.A")
    weak var weakSender: Sender?
    var token: (any NSObjectProtocol)?
    let fresh = Sender()
    do {
        let sender = Sender()
        weakSender = sender
        token = center.addObserver(forName: name, object: sender, queue: nil) { _ in log.calls += 1 }
    }
    r.record("sender_released", weakSender == nil)
    center.post(name: name, object: fresh)
    r.record("calls_new_object", log.calls)
    center.post(name: name, object: nil)
    r.record("calls_total_after_nil_post", log.calls)
    if let token { center.removeObserver(token) }
}
