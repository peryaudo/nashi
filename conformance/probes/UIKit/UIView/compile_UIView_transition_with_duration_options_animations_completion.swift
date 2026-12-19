// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_transition_with_duration_options_animations_completion(_ r: Recorder) {
    let _: (UIView, TimeInterval, UIView.AnimationOptions, (() -> Void)?, ((Bool) -> Void)?) -> Void = { UIView.transition(with: $0, duration: $1, options: $2, animations: $3, completion: $4) }
    r.record("compiled", true)
}
