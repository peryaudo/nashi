// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p1_plain(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var received: [Notification] = []
    }
    let log = Log()
    let sender = NSObject()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p1_plain.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in log.received.append(note) }
    center.post(name: name, object: sender, userInfo: ["k": "v"])
    r.record("calls", log.received.count)
    if let note = log.received.first {
        r.record("name", note.name.rawValue)
        r.record("object_identical", note.object.map { ($0 as AnyObject) === sender } ?? false)
        r.record("userInfo_count", note.userInfo?.count ?? -1)
        r.record("userInfo_k", note.userInfo?["k"] as? String ?? "<none>")
    }
    center.removeObserver(token)
}
