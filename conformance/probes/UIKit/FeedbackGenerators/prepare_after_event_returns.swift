// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_prepare_after_event_returns(_ r: Recorder) {
    let impact = UIImpactFeedbackGenerator(style: .light)
    let notification = UINotificationFeedbackGenerator()
    let selection = UISelectionFeedbackGenerator()
    impact.impactOccurred()
    impact.prepare()
    r.record("impact", true)
    notification.notificationOccurred(.success)
    notification.prepare()
    r.record("notification", true)
    selection.selectionChanged()
    selection.prepare()
    r.record("selection", true)
}
