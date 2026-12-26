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
func probe_UIKit_ObjectAccessibility_post_scroll_layout_and_other_arguments(_ r: Recorder) {
    let log = NoticeLog()
    let token = observeNotices(log)
    defer { NotificationCenter.default.removeObserver(token) }
    UIAccessibility.post(notification: .pageScrolled, argument: "Page 2 of 5")
    UIAccessibility.post(notification: .pageScrolled, argument: nil)
    UIAccessibility.post(notification: .layoutChanged, argument: NSObject())
    UIAccessibility.post(notification: .announcement, argument: NSAttributedString(string: "Moved"))
    r.record("returned", true)
    ProbeRunLoop.run(for: 0.1)
    r.record("notices", log.names)
}
