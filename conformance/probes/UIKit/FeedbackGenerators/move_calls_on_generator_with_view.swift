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
func probe_UIKit_FeedbackGenerators_move_calls_on_generator_with_view(_ r: Recorder) {
    let first = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    let second = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    let generator = UIImpactFeedbackGenerator(view: first)
    generator.willMove(to: second)
    r.record("after_will_other", state(generator, first, second))
    generator.didMove(to: second)
    r.record("after_did_other", state(generator, first, second))
    generator.willMove(to: nil)
    r.record("after_will_nil", state(generator, first, second))
    generator.didMove(to: nil)
    r.record("after_did_nil", state(generator, first, second))
    generator.didMove(to: first)
    r.record("after_did_first_again", state(generator, first, second))
    withExtendedLifetime((first, second)) {}
}
