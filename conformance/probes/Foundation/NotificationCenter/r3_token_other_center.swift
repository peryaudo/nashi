// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r3_token_other_center(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let c1 = NotificationCenter()
    let c2 = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r3_token_other_center.A")
    let token = c1.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    c2.removeObserver(token)
    c1.post(name: name, object: nil)
    r.record("calls_after_removal_from_other_center", log.calls)
    c1.removeObserver(token)
}
