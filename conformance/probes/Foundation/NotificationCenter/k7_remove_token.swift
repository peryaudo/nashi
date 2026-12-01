// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k7_remove_token(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.k7_remove_token.A")
    let token: any NSObjectProtocol = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    center.removeObserver(token)
    center.post(name: name, object: nil)
    r.record("after_removeObserver", log.calls)
}
