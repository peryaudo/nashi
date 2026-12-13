// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n6_empty_name_vs_nil(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var anyName = 0
        var emptyName = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let empty = Notification.Name("")
    let other = Notification.Name("probe.NotificationCenter.n6_empty_name_vs_nil.A")
    let t1 = center.addObserver(forName: nil, object: nil, queue: nil) { note in
        if note.name == empty || note.name == other { log.anyName += 1 }
    }
    let t2 = center.addObserver(forName: empty, object: nil, queue: nil) { _ in log.emptyName += 1 }
    center.post(name: empty, object: nil)
    r.record("nil_block_after_empty_post", log.anyName)
    r.record("empty_block_after_empty_post", log.emptyName)
    center.post(name: other, object: nil)
    r.record("nil_block_after_two_posts", log.anyName)
    r.record("empty_block_after_two_posts", log.emptyName)
    center.removeObserver(t1)
    center.removeObserver(t2)
}
