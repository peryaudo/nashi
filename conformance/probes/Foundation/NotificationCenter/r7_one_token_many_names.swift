// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_r7_one_token_many_names(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
    }
    let log = Log()
    let center = NotificationCenter()
    let names = ["A", "B", "C"].map { Notification.Name("probe.NotificationCenter.r7_one_token_many_names." + $0) }
    let block: @Sendable (Notification) -> Void = { note in log.items.append(note.name.rawValue) }
    let tokens = names.map { center.addObserver(forName: $0, object: nil, queue: nil, using: block) }
    center.removeObserver(tokens[1])
    var counts: [Int] = []
    for name in names {
        let before = log.items.count
        center.post(name: name, object: nil)
        counts.append(log.items.count - before)
    }
    r.record("calls_A_B_C", counts)
    for token in tokens { center.removeObserver(token) }
}
