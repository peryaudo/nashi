// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m3_add_during_delivery_other(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var added: [any NSObjectProtocol] = []
        var xCalls = 0
        var newCalls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m3_add_during_delivery_other.A")
    let tokenX = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.xCalls += 1
        if box.added.count < 2 {
            box.added.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in box.newCalls += 1 })
        }
    }
    var counts: [Int] = []
    for _ in 0..<3 {
        let before = box.newCalls
        center.post(name: name, object: nil)
        counts.append(box.newCalls - before)
    }
    r.record("new_block_calls_per_post", counts)
    r.record("x_calls", box.xCalls)
    center.removeObserver(tokenX)
    for t in box.added { center.removeObserver(t) }
}
