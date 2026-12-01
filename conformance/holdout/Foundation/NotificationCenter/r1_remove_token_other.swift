// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r1_remove_token_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r1_remove_token_other.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    center.post(name: name, object: nil)
    r.record("before_removal", log.calls)
    center.post(name: name, object: nil)
    center.removeObserver(token)
    center.post(name: name, object: nil)
    center.post(name: name, object: nil)
    r.record("after_removal", log.calls)
}
