// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b11_post_fields(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var name = ""
        var object: AnyObject?
        var value = -1
    }
    let log = Log()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.b11_post_fields.A")
    let sender = NSObject()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in
        log.name = note.name.rawValue
        log.object = note.object as AnyObject?
        log.value = note.userInfo?["k"] as? Int ?? -1
    }
    let ns = NSNotification(name: name, object: sender, userInfo: ["k": 7])
    center.post(ns as Notification)
    r.record("name", log.name)
    r.record("object_identical", log.object === sender)
    r.record("value", log.value)
    center.removeObserver(token)
}
