// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m1_one_time_other(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var token: (any NSObjectProtocol)?
        var calls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m1_one_time_other.A")
    box.token = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.calls += 1
        if let token = box.token {
            center.removeObserver(token)
        }
    }
    var counts: [Int] = []
    for _ in 0..<5 {
        center.post(name: name, object: NSObject())
        counts.append(box.calls)
    }
    r.record("calls_after_each_post", counts)
    if let token = box.token {
        center.removeObserver(token)
    }
}
