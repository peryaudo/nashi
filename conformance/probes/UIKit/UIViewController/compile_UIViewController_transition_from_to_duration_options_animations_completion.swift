// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_transition_from_to_duration_options_animations_completion(_ r: Recorder) {
    let _: (UIViewController, UIViewController, UIViewController, TimeInterval, UIView.AnimationOptions, (() -> Void)?, ((Bool) -> Void)?) -> Void = { $0.transition(from: $1, to: $2, duration: $3, options: $4, animations: $5, completion: $6) }
    r.record("compiled", true)
}
