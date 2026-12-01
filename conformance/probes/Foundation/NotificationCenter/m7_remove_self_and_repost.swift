// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m7_remove_self_and_repost(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var token: (any NSObjectProtocol)?
        var calls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m7_remove_self_and_repost.A")
    box.token = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.calls += 1
        if let token = box.token { center.removeObserver(token) }
        if box.calls < 3 {
            center.post(name: name, object: nil)
        }
    }
    center.post(name: name, object: nil)
    r.record("calls", box.calls)
    if let token = box.token { center.removeObserver(token) }
}
