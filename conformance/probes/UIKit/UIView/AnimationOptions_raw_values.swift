// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_AnimationOptions_raw_values(_ r: Recorder) {
    r.record("layoutSubviews", UIView.AnimationOptions.layoutSubviews.rawValue)
    r.record("allowUserInteraction", UIView.AnimationOptions.allowUserInteraction.rawValue)
    r.record("beginFromCurrentState", UIView.AnimationOptions.beginFromCurrentState.rawValue)
    r.record("repeat", UIView.AnimationOptions.repeat.rawValue)
    r.record("autoreverse", UIView.AnimationOptions.autoreverse.rawValue)
    r.record("overrideInheritedDuration", UIView.AnimationOptions.overrideInheritedDuration.rawValue)
    r.record("overrideInheritedCurve", UIView.AnimationOptions.overrideInheritedCurve.rawValue)
    r.record("allowAnimatedContent", UIView.AnimationOptions.allowAnimatedContent.rawValue)
    r.record("showHideTransitionViews", UIView.AnimationOptions.showHideTransitionViews.rawValue)
    r.record("overrideInheritedOptions", UIView.AnimationOptions.overrideInheritedOptions.rawValue)
    r.record("curveEaseInOut", UIView.AnimationOptions.curveEaseInOut.rawValue)
    r.record("curveEaseIn", UIView.AnimationOptions.curveEaseIn.rawValue)
    r.record("curveEaseOut", UIView.AnimationOptions.curveEaseOut.rawValue)
    r.record("curveLinear", UIView.AnimationOptions.curveLinear.rawValue)
    r.record("transitionFlipFromLeft", UIView.AnimationOptions.transitionFlipFromLeft.rawValue)
    r.record("transitionFlipFromRight", UIView.AnimationOptions.transitionFlipFromRight.rawValue)
    r.record("transitionCurlUp", UIView.AnimationOptions.transitionCurlUp.rawValue)
    r.record("transitionCurlDown", UIView.AnimationOptions.transitionCurlDown.rawValue)
    r.record("transitionCrossDissolve", UIView.AnimationOptions.transitionCrossDissolve.rawValue)
    r.record("transitionFlipFromTop", UIView.AnimationOptions.transitionFlipFromTop.rawValue)
    r.record("transitionFlipFromBottom", UIView.AnimationOptions.transitionFlipFromBottom.rawValue)
    r.record("preferredFramesPerSecond30", UIView.AnimationOptions.preferredFramesPerSecond30.rawValue)
    r.record("preferredFramesPerSecond60", UIView.AnimationOptions.preferredFramesPerSecond60.rawValue)
    r.record("flushUpdates", UIView.AnimationOptions.flushUpdates.rawValue)
    let empty: UIView.AnimationOptions = []
    r.record("empty", empty.rawValue)
    let combined: UIView.AnimationOptions = [.layoutSubviews, .allowUserInteraction, .beginFromCurrentState, .repeat, .autoreverse, .overrideInheritedDuration, .overrideInheritedCurve, .allowAnimatedContent, .showHideTransitionViews, .overrideInheritedOptions, .curveEaseInOut, .curveEaseIn, .curveEaseOut, .curveLinear, .transitionFlipFromLeft, .transitionFlipFromRight, .transitionCurlUp, .transitionCurlDown, .transitionCrossDissolve, .transitionFlipFromTop, .transitionFlipFromBottom, .preferredFramesPerSecond30, .preferredFramesPerSecond60, .flushUpdates]
    r.record("combined", combined.rawValue)
}
