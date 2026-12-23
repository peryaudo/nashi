// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_repeated_hand_movement_calls_keep_binding(_ r: Recorder) {
    let home = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 16))
    let away = UIView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
    let bound = UISelectionFeedbackGenerator(view: home)
    let loose = UIImpactFeedbackGenerator(style: .rigid)
    for _ in 0..<2 {
        bound.didMove(to: away)
        bound.willMove(to: nil)
        loose.didMove(to: home)
        loose.willMove(to: away)
    }
    r.record("bound_home", bound.view === home)
    r.record("bound_away", bound.view === away)
    r.record("loose_nil", loose.view == nil)
    withExtendedLifetime((home, away)) {}
}
