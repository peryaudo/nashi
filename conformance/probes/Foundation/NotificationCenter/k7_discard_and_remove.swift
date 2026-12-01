// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k7_discard_and_remove(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var a = 0
        var b = 0
        var c = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let nameA = Notification.Name("probe.NotificationCenter.k7_discard_and_remove.A")
    let nameB = Notification.Name("probe.NotificationCenter.k7_discard_and_remove.B")
    let nameC = Notification.Name("probe.NotificationCenter.k7_discard_and_remove.C")
    center.addObserver(forName: nameA, object: nil, queue: nil) { _ in log.a += 1 }
    let tokenB: any NSObjectProtocol = center.addObserver(forName: nameB, object: nil, queue: nil) { _ in log.b += 1 }
    let tokenC: any NSObjectProtocol = center.addObserver(forName: nameC, object: nil, queue: nil) { _ in log.c += 1 }
    center.post(name: nameA, object: nil)
    r.record("bare_call_registered", log.a)
    center.removeObserver(tokenB)
    center.post(name: nameB, object: nil)
    r.record("after_removeObserver", log.b)
    center.removeObserver(tokenC, name: nameC, object: nil)
    center.post(name: nameC, object: nil)
    r.record("after_removeObserver_name_object", log.c)
}
