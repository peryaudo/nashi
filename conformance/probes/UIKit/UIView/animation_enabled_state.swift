// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_animation_enabled_state(_ r: Recorder) {
    let original = UIView.areAnimationsEnabled
    defer { UIView.setAnimationsEnabled(original) }
    r.record("before", UIView.areAnimationsEnabled)
    r.record("durationBefore", UIView.inheritedAnimationDuration)
    UIView.setAnimationsEnabled(false)
    r.record("disabled", UIView.areAnimationsEnabled)
    r.record("durationDisabled", UIView.inheritedAnimationDuration)
    UIView.setAnimationsEnabled(original)
    r.record("restored", UIView.areAnimationsEnabled)
    r.record("durationRestored", UIView.inheritedAnimationDuration)
}
