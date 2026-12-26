// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class NoticeLog: @unchecked Sendable {
    var names: [String] = []
}

private func observeNotices(_ log: NoticeLog) -> any NSObjectProtocol {
    NotificationCenter.default.addObserver(forName: nil, object: nil, queue: nil) { note in
        if Thread.isMainThread && note.name.rawValue.contains("ccessib") {
            log.names.append(note.name.rawValue)
        }
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_post_announcement_arguments(_ r: Recorder) {
    let log = NoticeLog()
    let token = observeNotices(log)
    defer { NotificationCenter.default.removeObserver(token) }
    UIAccessibility.post(notification: .announcement, argument: "Saved")
    UIAccessibility.post(notification: .announcement, argument: "")
    UIAccessibility.post(notification: .announcement, argument: nil)
    UIAccessibility.post(notification: .announcement, argument: NSAttributedString(string: "Queued"))
    UIAccessibility.post(notification: UIAccessibility.Notification(rawValue: 9999), argument: NSNumber(value: 12))
    r.record("returned", true)
    ProbeRunLoop.run(for: 0.1)
    r.record("notices", log.names)
}
