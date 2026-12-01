// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r8_discarded_token(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r8_discarded_token.A")
    do {
        _ = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    }
    center.post(name: name, object: nil)
    r.record("calls", log.calls)
}
