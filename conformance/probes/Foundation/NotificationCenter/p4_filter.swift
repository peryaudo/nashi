// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p4_filter(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var nameOnly: [String] = []
        var objectOnly: [String] = []
        var both: [String] = []
        var neither: [String] = []
        var current = ""
    }
    let log = Log()
    let o1 = NSObject()
    let o2 = NSObject()
    let center = NotificationCenter()
    let a = Notification.Name("probe.NotificationCenter.p4_filter.A")
    let b = Notification.Name("probe.NotificationCenter.p4_filter.B")
    let tokens: [any NSObjectProtocol] = [
        center.addObserver(forName: a, object: nil, queue: nil) { _ in log.nameOnly.append(log.current) },
        center.addObserver(forName: nil, object: o1, queue: nil) { _ in log.objectOnly.append(log.current) },
        center.addObserver(forName: a, object: o1, queue: nil) { _ in log.both.append(log.current) },
        center.addObserver(forName: nil, object: nil, queue: nil) { _ in log.neither.append(log.current) },
    ]
    let posts: [(String, Notification.Name, NSObject?)] = [
        ("A-nil", a, nil), ("A-o1", a, o1), ("A-o2", a, o2),
        ("B-nil", b, nil), ("B-o1", b, o1), ("B-o2", b, o2),
    ]
    for (tag, name, object) in posts {
        log.current = tag
        center.post(name: name, object: object)
    }
    r.record("name_A_object_nil", log.nameOnly)
    r.record("name_nil_object_o1", log.objectOnly)
    r.record("name_A_object_o1", log.both)
    r.record("name_nil_object_nil", log.neither)
    for token in tokens { center.removeObserver(token) }
}
