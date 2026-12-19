// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_transition_from_to_duration_options_completion(_ r: Recorder) {
    let _: (UIView, UIView, TimeInterval, UIView.AnimationOptions, ((Bool) -> Void)?) -> Void = { UIView.transition(from: $0, to: $1, duration: $2, options: $3, completion: $4) }
    r.record("compiled", true)
}
