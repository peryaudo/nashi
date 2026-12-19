// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_animate_withDuration_delay_usingSpringWithDamping_initialSpringVelocity_options_animations_completion(_ r: Recorder) {
    let _: (TimeInterval, TimeInterval, CGFloat, CGFloat, UIView.AnimationOptions, @escaping () -> Void, ((Bool) -> Void)?) -> Void = { UIView.animate(withDuration: $0, delay: $1, usingSpringWithDamping: $2, initialSpringVelocity: $3, options: $4, animations: $5, completion: $6) }
    r.record("compiled", true)
}
