// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r2_remove_foreign_token(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var own = 0
        var foreign = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let other = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r2_remove_foreign_token.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.own += 1 }
    let foreign = other.addObserver(forName: name, object: nil, queue: nil) { _ in log.foreign += 1 }
    center.post(name: name, object: nil)
    r.record("before", log.own)
    center.removeObserver(foreign)
    r.record("removal_returned", true)
    center.post(name: name, object: nil)
    r.record("after", log.own)
    center.removeObserver(token)
    other.removeObserver(foreign)
}
