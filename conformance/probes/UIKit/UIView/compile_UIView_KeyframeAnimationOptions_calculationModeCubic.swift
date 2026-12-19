// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_KeyframeAnimationOptions_calculationModeCubic(_ r: Recorder) {
    let _: UIView.KeyframeAnimationOptions = UIView.KeyframeAnimationOptions.calculationModeCubic
    r.record("compiled", true)
}
