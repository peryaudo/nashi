// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_KeyframeAnimationOptions_raw_values(_ r: Recorder) {
    r.record("layoutSubviews", UIView.KeyframeAnimationOptions.layoutSubviews.rawValue)
    r.record("allowUserInteraction", UIView.KeyframeAnimationOptions.allowUserInteraction.rawValue)
    r.record("beginFromCurrentState", UIView.KeyframeAnimationOptions.beginFromCurrentState.rawValue)
    r.record("repeat", UIView.KeyframeAnimationOptions.repeat.rawValue)
    r.record("autoreverse", UIView.KeyframeAnimationOptions.autoreverse.rawValue)
    r.record("overrideInheritedDuration", UIView.KeyframeAnimationOptions.overrideInheritedDuration.rawValue)
    r.record("overrideInheritedOptions", UIView.KeyframeAnimationOptions.overrideInheritedOptions.rawValue)
    r.record("calculationModeLinear", UIView.KeyframeAnimationOptions.calculationModeLinear.rawValue)
    r.record("calculationModeDiscrete", UIView.KeyframeAnimationOptions.calculationModeDiscrete.rawValue)
    r.record("calculationModePaced", UIView.KeyframeAnimationOptions.calculationModePaced.rawValue)
    r.record("calculationModeCubic", UIView.KeyframeAnimationOptions.calculationModeCubic.rawValue)
    r.record("calculationModeCubicPaced", UIView.KeyframeAnimationOptions.calculationModeCubicPaced.rawValue)
    let empty: UIView.KeyframeAnimationOptions = []
    r.record("empty", empty.rawValue)
    let combined: UIView.KeyframeAnimationOptions = [.layoutSubviews, .allowUserInteraction, .beginFromCurrentState, .repeat, .autoreverse, .overrideInheritedDuration, .overrideInheritedOptions, .calculationModeLinear, .calculationModeDiscrete, .calculationModePaced, .calculationModeCubic, .calculationModeCubicPaced]
    r.record("combined", combined.rawValue)
}
