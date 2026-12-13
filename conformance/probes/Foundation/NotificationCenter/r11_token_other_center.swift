// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r11_token_other_center(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let other = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r11_token_other_center.A")
    let token = other.addObserver(forName: name, object: nil, queue: nil) { _ in log.calls += 1 }
    center.removeObserver(token)
    other.post(name: name, object: nil)
    r.record("calls_on_other_after_removal_by_center", log.calls)
    other.removeObserver(token)
}
