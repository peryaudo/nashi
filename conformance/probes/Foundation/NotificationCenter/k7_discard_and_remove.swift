// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k7_discard_and_remove(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var a = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let nameA = Notification.Name("probe.NotificationCenter.k7_discard_and_remove.A")
    center.addObserver(forName: nameA, object: nil, queue: nil) { _ in log.a += 1 }
    center.post(name: nameA, object: nil)
    r.record("bare_call_registered", log.a)
}
