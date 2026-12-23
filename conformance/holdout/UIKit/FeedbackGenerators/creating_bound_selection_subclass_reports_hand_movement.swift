// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor private var calls: [String] = []
@MainActor private var knownView: UIView?

@MainActor
private func note(_ method: String, _ view: UIView?) {
    let argument = view == nil ? "nil" : (view === knownView ? "that_view" : "another")
    calls.append(method + ":" + argument)
}

private final class RecordingSelection: UISelectionFeedbackGenerator {
    override func willMove(to view: UIView?) {
        note("willMove", view)
        super.willMove(to: view)
    }
    override func didMove(to view: UIView?) {
        note("didMove", view)
        super.didMove(to: view)
    }
}

@MainActor
func probe_UIKit_FeedbackGenerators_creating_bound_selection_subclass_reports_hand_movement(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 260, height: 140))
    let hosted = UIView(frame: CGRect(x: 7, y: 9, width: 31, height: 17))
    window.addSubview(hosted)
    let orphan = UIView(frame: CGRect(x: 0, y: 0, width: 13, height: 29))
    for (label, view) in [("hosted", hosted), ("orphan", orphan)] {
        knownView = view
        calls = []
        let generator = RecordingSelection(view: view)
        r.record(label + "_calls", calls)
        r.record(label + "_bound", generator.view === view)
    }
    knownView = nil
    calls = []
}
