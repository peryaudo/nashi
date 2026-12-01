// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_p12_keep_notification(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var insideName = ""
        var kept: Notification?
    }
    let log = Log()
    let sender = NSObject()
    let center = NotificationCenter()
    let name = Notification.Name("probe.NotificationCenter.p12_keep_notification.A")
    let token = center.addObserver(forName: name, object: nil, queue: nil) { note in
        log.insideName = note.name.rawValue
        log.kept = note
    }
    center.post(name: name, object: sender, userInfo: ["k": 1, "j": 2])
    center.removeObserver(token)
    r.record("inside_name", log.insideName)
    r.record("kept", log.kept != nil)
    if let kept = log.kept {
        r.record("kept_name", kept.name.rawValue)
        r.record("kept_userInfo_count", kept.userInfo?.count ?? -1)
        r.record("kept_object_identical", kept.object.map { ($0 as AnyObject) === sender } ?? false)
    }
}
