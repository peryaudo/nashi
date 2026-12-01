// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r2_remove_unregistered_object(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let stranger = NSObject()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r2_remove_unregistered_object.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    center.post(name: name, object: nil)
    r.record("before", log.calls)
    center.removeObserver(stranger)
    r.record("removal_returned", true)
    center.post(name: name, object: nil)
    r.record("after", log.calls)
    center.removeObserver(token)
}
