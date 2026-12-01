// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r10_token_object(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.r10_token_object.A")
    let block: @Sendable (Notification) -> Void = { _ in log.calls += 1 }
    let first = center.addObserver(forName: name, object: nil, queue: nil, using: block)
    let second = center.addObserver(forName: name, object: nil, queue: nil, using: block)
    r.record("isEqual_itself", first.isEqual(first))
    r.record("isEqual_other_token", first.isEqual(second))
    center.removeObserver(second)
    var counts: [Int] = []
    for _ in 0..<3 {
        let before = log.calls
        center.post(name: name, object: nil)
        counts.append(log.calls - before)
    }
    center.removeObserver(first, name: name, object: nil)
    let before = log.calls
    center.post(name: name, object: nil)
    counts.append(log.calls - before)
    r.record("calls_three_posts_then_after_removal", counts)
}
