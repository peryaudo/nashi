// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_l4_capture_deinit_posts(_ r: Recorder) {
    final class Counter: @unchecked Sendable {
        var a = 0
        var b = 0
    }
    final class Poster: @unchecked Sendable {
        let center: NotificationCenter
        let name: Notification.Name
        init(_ center: NotificationCenter, _ name: Notification.Name) {
            self.center = center
            self.name = name
        }
        deinit { center.post(name: name, object: nil) }
    }
    let counter = Counter()
    let center = NotificationCenter()
    let nameA = Notification.Name("probe.NotificationCenter.l4_capture_deinit_posts.A")
    let nameB = Notification.Name("probe.NotificationCenter.l4_capture_deinit_posts.B")
    func register() -> any NSObjectProtocol {
        let poster = Poster(center, nameB)
        return center.addObserver(forName: nameA, object: nil, queue: nil) { _ in
            counter.a += 1
            _ = poster
        }
    }
    let blockB = center.addObserver(forName: nameB, object: nil, queue: nil) { _ in counter.b += 1 }
    let token = register()
    center.removeObserver(token)
    r.record("remove_returned", true)
    r.record("calls_B_after_removal", counter.b)
    center.post(name: nameA, object: nil)
    r.record("calls_A_after_removal", counter.a)
    center.removeObserver(blockB)
}
