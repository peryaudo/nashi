// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_KeyframeAnimationOptions_calculationModeLinear(_ r: Recorder) {
    let _: UIView.KeyframeAnimationOptions = UIView.KeyframeAnimationOptions.calculationModeLinear
    r.record("compiled", true)
}
