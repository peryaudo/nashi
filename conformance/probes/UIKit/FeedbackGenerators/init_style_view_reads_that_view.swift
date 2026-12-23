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

    // What `view` reads inside the overrides, and after an initializer whose overrides skip super.
    for (name, view) in [("attached", attached), ("detached", detached)] {
        knownView = view
        reads = []
        let reading = RecordingImpact(style: .medium, view: view)
        r.record(name + "_override_reads", reads)
        r.record(name + "_view_after", seen(reading))
        reads = []
        calls = []
        let skippingImpact = SkippingImpact(style: .medium, view: view)
        r.record(name + "_skipping_super_calls", calls)
        r.record(name + "_skipping_super_reads", reads)
        r.record(name + "_skipping_super_view_after", seen(skippingImpact))
    }
    knownView = nil
    calls = []
    reads = []
}
