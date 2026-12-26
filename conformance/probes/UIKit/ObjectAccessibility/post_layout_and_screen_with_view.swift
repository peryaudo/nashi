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
func probe_UIKit_ObjectAccessibility_post_layout_and_screen_with_view(_ r: Recorder) {
    let log = NoticeLog()
    let token = observeNotices(log)
    defer { NotificationCenter.default.removeObserver(token) }
    let view = UIView(frame: CGRect(x: 1, y: 2, width: 30, height: 40))
    view.accessibilityLabel = "target"
    UIAccessibility.post(notification: .layoutChanged, argument: view)
    UIAccessibility.post(notification: .screenChanged, argument: view)
    UIAccessibility.post(notification: .screenChanged, argument: nil)
    r.record("label", view.accessibilityLabel)
    r.record("element", view.isAccessibilityElement)
    r.record("hidden", view.isHidden)
    r.record("frameWidth", view.frame.width)
    ProbeRunLoop.run(for: 0.1)
    r.record("notices", log.names)
}
