// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_animateKeyframes_withDuration_delay_options_animations_async(_ r: Recorder) {
    let _: @MainActor (TimeInterval, TimeInterval, UIView.KeyframeAnimationOptions, @escaping () -> Void) async -> Bool = UIView.animateKeyframes(withDuration:delay:options:animations:)
    r.record("compiled", true)
}
