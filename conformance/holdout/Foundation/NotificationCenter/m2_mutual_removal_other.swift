// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m2_mutual_removal_other(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var tokens: [any NSObjectProtocol] = []
        var calls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m2_mutual_removal_other.A")
    for _ in 0..<4 {
        box.tokens.append(center.addObserver(forName: name, object: nil, queue: nil) { _ in
            box.calls += 1
            for t in box.tokens { center.removeObserver(t) }
        })
    }
    center.post(name: name, object: nil)
    let first = box.calls
    center.post(name: name, object: nil)
    r.record("blocks_called_first_post", first)
    r.record("blocks_called_second_post", box.calls - first)
    for t in box.tokens { center.removeObserver(t) }
}
