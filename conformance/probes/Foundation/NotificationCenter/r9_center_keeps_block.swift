// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r9_center_keeps_block(_ r: Recorder) {
    final class Captured {}
    final class Holder: @unchecked Sendable {
        let captured: Captured
        var calls = 0
        init(_ captured: Captured) { self.captured = captured }
    }
    final class Tokens: @unchecked Sendable {
        var token: (any NSObjectProtocol)?
    }
    let tokens = Tokens()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r9_center_keeps_block.A")
    weak var weakCaptured: Captured?
    do {
        let holder = Holder(Captured())
        weakCaptured = holder.captured
        tokens.token = center.addObserver(forName: name, object: nil, queue: nil) { _ in holder.calls += 1 }
    }
    center.post(name: name, object: nil)
    r.record("nil_while_registered", weakCaptured == nil)
    if let token = tokens.token {
        center.removeObserver(token)
    }
    tokens.token = nil
    r.record("nil_after_removal", weakCaptured == nil)
}
