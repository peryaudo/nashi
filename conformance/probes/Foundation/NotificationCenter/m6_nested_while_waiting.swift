// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m6_nested_while_waiting(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var outerCalls = 0
        var innerCalls = 0
        var posted = false
        var seenByInner: [Int] = []
    }
    let box = Box()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.m6_nested_while_waiting.A")
    let b = Notification.Name("probe.NotificationCenter.m6_nested_while_waiting.B")
    let outer: @Sendable (Notification) -> Void = { _ in
        box.outerCalls += 1
        if !box.posted {
            box.posted = true
            center.post(name: b, object: nil)
        }
    }
    let tokens: [any NSObjectProtocol] = [
        center.addObserver(forName: a, object: nil, queue: nil, using: outer),
        center.addObserver(forName: a, object: nil, queue: nil, using: outer),
        center.addObserver(forName: b, object: nil, queue: nil) { _ in
            box.innerCalls += 1
            box.seenByInner.append(box.outerCalls)
        },
    ]
    center.post(name: a, object: nil)
    r.record("outer_called_when_inner_ran", box.seenByInner)
    r.record("outer_calls", box.outerCalls)
    r.record("inner_calls", box.innerCalls)
    for token in tokens { center.removeObserver(token) }
}
