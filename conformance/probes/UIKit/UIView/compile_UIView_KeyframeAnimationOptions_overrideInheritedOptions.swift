// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_KeyframeAnimationOptions_overrideInheritedOptions(_ r: Recorder) {
    let _: UIView.KeyframeAnimationOptions = UIView.KeyframeAnimationOptions.overrideInheritedOptions
    r.record("compiled", true)
}
