// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p3_post_variants_other(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var received: [Notification] = []
    }
    let log = Log()
    let sender = NSMutableArray()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p3_post_variants_other.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in log.received.append(note) }
    // Each entry: [object is nil, userInfo is nil, userInfo count (-1 for nil), calls of this post].
    func observe(_ key: String, _ post: () -> Void) {
        let before = log.received.count
        post()
        let calls = log.received.count - before
        if let note = log.received.last, calls > 0 {
            r.record(key, [note.object == nil ? 1 : 0, note.userInfo == nil ? 1 : 0, note.userInfo?.count ?? -1, calls])
        } else {
            r.record(key, [calls])
        }
    }
    observe("name_object_nil") { center.post(name: name, object: nil) }
    observe("name_object_sender") { center.post(name: name, object: sender) }
    observe("userInfo_nil") { center.post(name: name, object: nil, userInfo: nil) }
    observe("userInfo_empty") { center.post(name: name, object: nil, userInfo: [:]) }
    observe("userInfo_one") { center.post(name: name, object: nil, userInfo: ["a": "b", "c": 2]) }
    observe("notification_name_only") { center.post(Notification(name: name)) }
    observe("notification_sender") { center.post(Notification(name: name, object: sender)) }
    observe("notification_userInfo_empty") { center.post(Notification(name: name, object: nil, userInfo: [:])) }
    observe("notification_userInfo_one") { center.post(Notification(name: name, object: nil, userInfo: ["a": "b", "c": 2])) }
    center.removeObserver(token)
}
