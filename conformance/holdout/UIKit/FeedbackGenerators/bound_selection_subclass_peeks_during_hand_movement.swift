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

@MainActor private var reads: [String] = []

@MainActor
private func seen(_ generator: UIFeedbackGenerator) -> String {
    guard let view = generator.view else { return "nil" }
    return view === knownView ? "that_view" : "another"
}

private final class SkippingSelection: UISelectionFeedbackGenerator {
    override func willMove(to view: UIView?) {
        note("willMove", view)
        reads.append("willMove:" + seen(self))
    }
    override func didMove(to view: UIView?) {
        note("didMove", view)
        reads.append("didMove:" + seen(self))
    }
}

private final class RecordingSelection: UISelectionFeedbackGenerator {
    override func willMove(to view: UIView?) {
        note("willMove", view)
        reads.append("willMove:before_super:" + seen(self))
        super.willMove(to: view)
        reads.append("willMove:after_super:" + seen(self))
    }
    override func didMove(to view: UIView?) {
        note("didMove", view)
        reads.append("didMove:before_super:" + seen(self))
        super.didMove(to: view)
        reads.append("didMove:after_super:" + seen(self))
    }
}

@MainActor
func probe_UIKit_FeedbackGenerators_bound_selection_subclass_peeks_during_hand_movement(_ r: Recorder) {
    let shell = UIView(frame: CGRect(x: 3, y: 5, width: 71, height: 43))
    let leaf = UIView(frame: CGRect(x: 1, y: 2, width: 11, height: 19))
    shell.addSubview(leaf)
    knownView = leaf
    calls = []
    reads = []
    let peeking = RecordingSelection(view: leaf)
    r.record("peeking_reads", reads)
    r.record("peeking_view", seen(peeking))
    calls = []
    reads = []
    let mute = SkippingSelection(view: leaf)
    r.record("mute_calls", calls)
    r.record("mute_reads", reads)
    r.record("mute_view", seen(mute))
    knownView = nil
    calls = []
    reads = []
}
