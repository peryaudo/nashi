// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_m5_nested_depth_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var items: [String] = []
        var entries = 0
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.m5_nested_depth_other.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { _ in
        let depth = log.entries
        log.entries += 1
        log.items.append("begin\(depth)")
        if log.entries < 4 {
            center.post(name: name, object: nil)
        }
        log.items.append("end\(depth)")
    }
    center.post(name: name, object: nil)
    r.record("log", log.items)
    r.record("calls", log.entries)
    center.removeObserver(token)
}
