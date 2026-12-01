// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n4_empty_name(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var empty = 0
        var other = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let empty = Notification.Name("")
    let other = Notification.Name("probe.NotificationCenter.n4_empty_name.B")
    let tokenEmpty = center.addObserver(forName: empty, object: nil, queue: nil) { _ in log.empty += 1 }
    let tokenOther = center.addObserver(forName: other, object: nil, queue: nil) { _ in log.other += 1 }
    center.post(name: empty, object: nil)
    r.record("empty_block_calls", log.empty)
    r.record("other_block_calls", log.other)
    let emptyBefore = log.empty
    center.post(name: other, object: nil)
    r.record("empty_block_calls_on_other_post", log.empty - emptyBefore)
    center.removeObserver(tokenEmpty)
    center.removeObserver(tokenOther)
}
