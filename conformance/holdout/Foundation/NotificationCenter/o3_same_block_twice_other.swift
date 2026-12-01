// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_o3_same_block_twice_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var calls = 0
    }
    let log = Log()
    let sender = NSObject()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.o3_same_block_twice_other.A")
    let block: @Sendable (Notification) -> Void = { _ in log.calls += 1 }
    let first = center.addObserver(forName: name, object: nil, queue: nil, using: block)
    let second = center.addObserver(forName: name, object: nil, queue: nil, using: block)
    r.record("tokens_identical", (first as AnyObject) === (second as AnyObject))
    center.post(name: name, object: sender)
    r.record("calls_both_registered", log.calls)
    center.removeObserver(first)
    log.calls = 0
    center.post(name: name, object: sender)
    r.record("calls_after_removing_first", log.calls)
    center.removeObserver(second)
}
