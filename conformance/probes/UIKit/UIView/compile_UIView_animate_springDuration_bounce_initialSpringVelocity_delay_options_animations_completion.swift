// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_animate_springDuration_bounce_initialSpringVelocity_delay_options_animations_completion(_ r: Recorder) {
    let _: (TimeInterval, CGFloat, CGFloat, TimeInterval, UIView.AnimationOptions, () -> Void, ((Bool) -> Void)?) -> Void = { UIView.animate(springDuration: $0, bounce: $1, initialSpringVelocity: $2, delay: $3, options: $4, animations: $5, completion: $6) }
    r.record("compiled", true)
}
