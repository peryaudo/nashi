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
func probe_UIKit_ObjectAccessibility_amber_kite_hovers(_ r: Recorder) {
    let log = NoticeLog()
    let token = observeNotices(log)
    defer { NotificationCenter.default.removeObserver(token) }
    let label = UILabel()
    label.text = "Ready"
    label.accessibilityLabel = "Waiting"
    UIAccessibility.post(notification: .layoutChanged, argument: label)
    UIAccessibility.post(notification: .announcement, argument: NSAttributedString(string: "Done"))
    UIAccessibility.post(notification: UIAccessibility.Notification(rawValue: 77), argument: 5)
    r.record("label", label.accessibilityLabel)
    r.record("text", label.text)
    ProbeRunLoop.run(for: 0.1)
    r.record("notices", log.names)
}
