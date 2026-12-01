// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m8_remove_all_during_delivery(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var tokens: [any NSObjectProtocol] = []
        var calls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m8_remove_all_during_delivery.A")
    // Whichever block is called first removes all five registrations, so the count does not depend on the order.
    let block: @Sendable (Notification) -> Void = { _ in
        box.calls += 1
        if box.calls == 1 {
            for token in box.tokens { center.removeObserver(token) }
        }
    }
    for _ in 0..<5 {
        box.tokens.append(center.addObserver(forName: name, object: nil, queue: nil, using: block))
    }
    center.post(name: name, object: nil)
    let first = box.calls
    center.post(name: name, object: nil)
    r.record("called_by_first_post", first)
    r.record("called_by_second_post", box.calls - first)
    for token in box.tokens { center.removeObserver(token) }
}
