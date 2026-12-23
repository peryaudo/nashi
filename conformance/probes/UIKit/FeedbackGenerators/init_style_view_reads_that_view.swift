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
}
