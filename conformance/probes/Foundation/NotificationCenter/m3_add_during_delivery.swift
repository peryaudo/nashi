// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m3_add_during_delivery(_ r: Recorder) {
    final class Box: @unchecked Sendable {
        var added: (any NSObjectProtocol)?
        var xCalls = 0
        var zCalls = 0
    }
    let box = Box()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m3_add_during_delivery.A")
    let tokenX = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        box.xCalls += 1
        if box.added == nil {
            box.added = center.addObserver(forName: name, object: nil, queue: nil) { _ in box.zCalls += 1 }
        }
    }
    center.post(name: name, object: nil)
    let afterFirst = box.zCalls
    center.post(name: name, object: nil)
    r.record("z_after_first_post", afterFirst)
    r.record("z_after_second_post", box.zCalls)
    r.record("x_calls", box.xCalls)
    center.removeObserver(tokenX)
    if let token = box.added { center.removeObserver(token) }
}
