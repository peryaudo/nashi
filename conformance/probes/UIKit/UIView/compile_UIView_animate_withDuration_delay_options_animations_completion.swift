// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_animate_withDuration_delay_options_animations_completion(_ r: Recorder) {
    let _: (TimeInterval, TimeInterval, UIView.AnimationOptions, @escaping () -> Void, ((Bool) -> Void)?) -> Void = { UIView.animate(withDuration: $0, delay: $1, options: $2, animations: $3, completion: $4) }
    r.record("compiled", true)
}
