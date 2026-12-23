// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_events_without_prepare_repeat(_ r: Recorder) {
    let impact = UIImpactFeedbackGenerator()
    let notification = UINotificationFeedbackGenerator()
    let selection = UISelectionFeedbackGenerator()
    for _ in 0..<3 {
        impact.impactOccurred()
        impact.impactOccurred(intensity: 0.5)
    }
    r.record("impact", true)
    for _ in 0..<3 {
        notification.notificationOccurred(.success)
        notification.notificationOccurred(.warning)
        notification.notificationOccurred(.error)
    }
    r.record("notification", true)
    for _ in 0..<3 {
        selection.selectionChanged()
    }
    r.record("selection", true)
}
