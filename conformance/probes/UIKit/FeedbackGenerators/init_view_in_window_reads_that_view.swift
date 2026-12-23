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

private final class SkippingImpact: UIImpactFeedbackGenerator {
    override func willMove(to view: UIView?) {
        note("willMove", view)
        reads.append("willMove:" + seen(self))
    }
    override func didMove(to view: UIView?) {
        note("didMove", view)
        reads.append("didMove:" + seen(self))
    }
}

private final class RecordingImpact: UIImpactFeedbackGenerator {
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

private final class RecordingNotification: UINotificationFeedbackGenerator {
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
func probe_UIKit_FeedbackGenerators_init_view_in_window_reads_that_view(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let view = UIView(frame: CGRect(x: 10, y: 10, width: 100, height: 100))
    window.addSubview(view)
    r.record("impact", state(UIImpactFeedbackGenerator(view: view), view))
    r.record("notification", state(UINotificationFeedbackGenerator(view: view), view))
    r.record("selection", state(UISelectionFeedbackGenerator(view: view), view))

    // Which overrides the initializer itself calls; the log is read before any other use.
    knownView = view
    calls = []
    let recordingImpact = RecordingImpact(view: view)
    r.record("impact_override_calls", calls)
    calls = []
    let recordingNotification = RecordingNotification(view: view)
    r.record("notification_override_calls", calls)
    withExtendedLifetime((recordingImpact, recordingNotification)) {}
    knownView = nil
    calls = []

    // What `view` reads inside the overrides, and after an initializer whose overrides skip super.
    knownView = view
    reads = []
    let readingImpact = RecordingImpact(view: view)
    r.record("impact_override_reads", reads)
    r.record("impact_view_after", seen(readingImpact))
    reads = []
    calls = []
    let skippingImpact = SkippingImpact(view: view)
    r.record("skipping_super_calls", calls)
    r.record("skipping_super_reads", reads)
    r.record("skipping_super_view_after", seen(skippingImpact))
    knownView = nil
    calls = []
    reads = []
}
