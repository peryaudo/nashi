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
func probe_UIKit_ObjectAccessibility_post_with_container_and_string_arguments(_ r: Recorder) {
    let log = NoticeLog()
    let token = observeNotices(log)
    defer { NotificationCenter.default.removeObserver(token) }
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    scroll.accessibilityLabel = "results"
    UIAccessibility.post(notification: .pageScrolled, argument: scroll)
    UIAccessibility.post(notification: .screenChanged, argument: "Settings")
    UIAccessibility.post(notification: .layoutChanged, argument: UINavigationItem(title: "Sorted"))
    UIAccessibility.post(notification: UIAccessibility.Notification(rawValue: 0), argument: nil)
    r.record("label", scroll.accessibilityLabel)
    r.record("offsetX", Double(scroll.contentOffset.x), as: .geometry)
    ProbeRunLoop.run(for: 0.1)
    r.record("notices", log.names)
}
