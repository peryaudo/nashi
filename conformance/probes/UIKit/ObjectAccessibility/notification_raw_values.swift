// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_notification_raw_values(_ r: Recorder) {
    let all: [(String, UIAccessibility.Notification)] = [
        ("announcement", .announcement), ("layoutChanged", .layoutChanged), ("screenChanged", .screenChanged),
        ("pageScrolled", .pageScrolled), ("pauseAssistiveTechnology", .pauseAssistiveTechnology),
        ("resumeAssistiveTechnology", .resumeAssistiveTechnology),
    ]
    for (name, notification) in all {
        r.record(name, notification.rawValue)
    }
    r.record("distinct", Set(all.map { $0.1 }).count)
    let rebuilt = UIAccessibility.Notification(rawValue: UIAccessibility.Notification.screenChanged.rawValue)
    r.record("rebuiltEquals", rebuilt == .screenChanged)
    r.record("unknownRaw", UIAccessibility.Notification(rawValue: 4242).rawValue)
}
