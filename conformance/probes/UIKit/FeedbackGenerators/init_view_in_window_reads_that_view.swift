// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func state(_ generator: UIFeedbackGenerator, _ first: UIView, _ second: UIView? = nil) -> String {
    guard let view = generator.view else { return "nil" }
    if view === first { return "first" }
    if view === second { return "second" }
    return "another"
}

@MainActor
func probe_UIKit_FeedbackGenerators_init_view_in_window_reads_that_view(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let view = UIView(frame: CGRect(x: 10, y: 10, width: 100, height: 100))
    window.addSubview(view)
    r.record("impact", state(UIImpactFeedbackGenerator(view: view), view))
    r.record("notification", state(UINotificationFeedbackGenerator(view: view), view))
    r.record("selection", state(UISelectionFeedbackGenerator(view: view), view))
}
