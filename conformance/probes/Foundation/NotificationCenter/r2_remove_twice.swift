// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r2_remove_twice(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var removed = 0
        var kept = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r2_remove_twice.A")
    let removed = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.removed += 1 }
    let kept = center.addObserver(forName: name, object: nil, queue: nil) { _ in log.kept += 1 }
    center.post(name: name, object: nil)
    r.record("before", [log.removed, log.kept])
    center.removeObserver(removed)
    center.post(name: name, object: nil)
    r.record("after_first_removal", [log.removed, log.kept])
    center.removeObserver(removed)
    r.record("second_removal_returned", true)
    center.post(name: name, object: nil)
    r.record("after_second_removal", [log.removed, log.kept])
    center.removeObserver(kept)
}
