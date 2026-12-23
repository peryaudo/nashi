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

private final class RecordingImpact: UIImpactFeedbackGenerator {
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
func probe_UIKit_FeedbackGenerators_init_style_view_reads_that_view(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let attached = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
    window.addSubview(attached)
    let detached = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
    let styles: [(String, UIImpactFeedbackGenerator.FeedbackStyle)] = [
        ("light", .light), ("medium", .medium), ("heavy", .heavy), ("soft", .soft), ("rigid", .rigid),
    ]
    for (name, style) in styles {
        r.record("attached_" + name, state(UIImpactFeedbackGenerator(style: style, view: attached), attached))
        r.record("detached_" + name, state(UIImpactFeedbackGenerator(style: style, view: detached), detached))
    }

    // Which overrides init(style:view:) itself calls.
    for (name, view) in [("attached", attached), ("detached", detached)] {
        knownView = view
        calls = []
        let recording = RecordingImpact(style: .medium, view: view)
        r.record(name + "_override_calls", calls)
        withExtendedLifetime(recording) {}
    }
    knownView = nil
    calls = []
}
