// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m2_mutual_removal(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var tokenX: (any NSObjectProtocol)?
        var tokenY: (any NSObjectProtocol)?
        var calls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m2_mutual_removal.A")
    box.tokenX = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.calls += 1
        if let other = box.tokenY { center.removeObserver(other) }
    }
    box.tokenY = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.calls += 1
        if let other = box.tokenX { center.removeObserver(other) }
    }
    center.post(name: name, object: nil)
    let first = box.calls
    center.post(name: name, object: nil)
    r.record("blocks_called_first_post", first)
    r.record("blocks_called_second_post", box.calls - first)
    if let token = box.tokenX { center.removeObserver(token) }
    if let token = box.tokenY { center.removeObserver(token) }
}
