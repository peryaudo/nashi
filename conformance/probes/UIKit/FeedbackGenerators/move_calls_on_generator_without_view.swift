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
func probe_UIKit_FeedbackGenerators_move_calls_on_generator_without_view(_ r: Recorder) {
    let first = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    let generator = UINotificationFeedbackGenerator()
    generator.willMove(to: first)
    r.record("after_will_view", state(generator, first))
    generator.didMove(to: first)
    r.record("after_did_view", state(generator, first))
    generator.willMove(to: nil)
    r.record("after_will_nil", state(generator, first))
    generator.didMove(to: nil)
    r.record("after_did_nil", state(generator, first))
    withExtendedLifetime(first) {}
}
