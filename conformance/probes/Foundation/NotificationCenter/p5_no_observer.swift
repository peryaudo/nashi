// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p5_no_observer(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let empty = NotificationCenter()
    empty.post(name: Notification.Name("probe.NotificationCenter.p5_no_observer.A"), object: nil)
    r.record("empty_center_returned", true)
    let center = NotificationCenter()
    let b = Notification.Name("probe.NotificationCenter.p5_no_observer.B")
    let c = Notification.Name("probe.NotificationCenter.p5_no_observer.C")
    let tokenB = center.addObserver(forName: b, object: nil, queue: nil) { _ in log.calls += 1 }
    let tokenC = center.addObserver(forName: c, object: nil, queue: nil) { _ in log.calls += 1 }
    center.post(name: Notification.Name("probe.NotificationCenter.p5_no_observer.A"), object: nil, userInfo: ["k": 1])
    r.record("other_names_calls", log.calls)
    center.removeObserver(tokenB)
    center.removeObserver(tokenC)
}
