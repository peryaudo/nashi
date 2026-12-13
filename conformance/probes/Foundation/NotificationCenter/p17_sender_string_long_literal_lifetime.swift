// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p17_sender_string_long_literal_lifetime(_ r: Recorder) {
    final class Log: @unchecked Sendable { var calls = 0 }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p17_sender_string_long_literal_lifetime.A")
    let token = center.addObserver(forName: name, object: "a literal string that is longer than fifteen bytes", queue: nil) { _ in
        log.calls += 1
    }
    autoreleasepool {}
    var counts: [Int] = []
    for _ in 0..<2 {
        let before = log.calls
        center.post(name: name, object: "a literal string that is longer than fifteen bytes")
        counts.append(log.calls - before)
    }
    let before = log.calls
    center.post(name: name, object: String(repeating: "a literal string ", count: 1) + "that is longer than fifteen bytes")
    counts.append(log.calls - before)
    r.record("calls_literal_literal_built", counts)
    center.removeObserver(token)
}
