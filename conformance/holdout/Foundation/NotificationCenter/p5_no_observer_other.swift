// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p5_no_observer_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let empty = NotificationCenter()
    empty.post(Notification(name: Notification.Name("probe.NotificationCenter.p5_no_observer_other.E")))
    r.record("empty_center_returned", true)
    let center = NotificationCenter()
    let b = Notification.Name("probe.NotificationCenter.p5_no_observer_other.B")
    let c = Notification.Name("probe.NotificationCenter.p5_no_observer_other.C")
    let tokenB = center.addObserver(forName: b, object: nil, queue: nil) { _ in log.calls += 1 }
    let tokenC = center.addObserver(forName: c, object: nil, queue: nil) { _ in log.calls += 1 }
    center.post(Notification(name: Notification.Name("probe.NotificationCenter.p5_no_observer_other.D"), object: NSObject()))
    r.record("other_names_calls", log.calls)
    center.removeObserver(tokenB)
    center.removeObserver(tokenC)
}
