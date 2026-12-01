// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b9_post_nsnotification(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var received: [Notification] = []
    }
    let log = Log()
    let sender = NSObject()
    let name = Notification.Name("probe.NotificationCenter.b9_post_nsnotification.A")
    let ns = NSNotification(name: name, object: sender, userInfo: ["k": "v"])
    let center = NotificationCenter()
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in log.received.append(note) }
    center.post(ns as Notification)
    center.removeObserver(token)
    r.record("calls", log.received.count)
    if let note = log.received.first {
        r.record("name", note.name.rawValue)
        r.record("object_identical", note.object.map { ($0 as AnyObject) === sender } ?? false)
        r.record("userInfo_k", note.userInfo?["k"] as? String ?? "<none>")
    }
    let convenience = NSNotification(name: name, object: sender)
    let designated = NSNotification(name: name, object: sender, userInfo: nil)
    r.record("inits_same_name", convenience.name == designated.name)
    r.record("inits_same_object", [convenience.object.map { ($0 as AnyObject) === sender } ?? false, designated.object.map { ($0 as AnyObject) === sender } ?? false])
    r.record("inits_userInfo_nil", [convenience.userInfo == nil, designated.userInfo == nil])
}
