// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p10_centers_separate(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var first = 0
        var second = 0
        var shared = 0
    }
    let log = Log()
    let c1 = NotificationCenter()
    let c2 = NotificationCenter()
    let main = NotificationCenter.default
    let name = Notification.Name("probe.NotificationCenter.p10_centers_separate.A")
    let t1 = c1.addObserver(forName: name, object: nil, queue: nil) { _ in log.first += 1 }
    let t2 = c2.addObserver(forName: name, object: nil, queue: nil) { _ in log.second += 1 }
    let t3 = main.addObserver(forName: name, object: nil, queue: nil) { _ in log.shared += 1 }
    c1.post(name: name, object: nil)
    r.record("after_c1", [log.first, log.second, log.shared])
    c2.post(name: name, object: nil)
    r.record("after_c2", [log.first, log.second, log.shared])
    main.post(name: name, object: nil)
    r.record("after_default", [log.first, log.second, log.shared])
    c1.removeObserver(t1)
    c2.removeObserver(t2)
    main.removeObserver(t3)
}
