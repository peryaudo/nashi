// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_status_values_unchanged_simulator(_ r: Recorder) {
    r.record("buttonShapesEnabled", UIAccessibility.buttonShapesEnabled)
    r.record("isVoiceOverRunning", UIAccessibility.isVoiceOverRunning)
    r.record("isSwitchControlRunning", UIAccessibility.isSwitchControlRunning)
    r.record("isAssistiveTouchRunning", UIAccessibility.isAssistiveTouchRunning)
    r.record("isVideoAutoplayEnabled", UIAccessibility.isVideoAutoplayEnabled)
    r.record("isBoldTextEnabled", UIAccessibility.isBoldTextEnabled)
    r.record("isClosedCaptioningEnabled", UIAccessibility.isClosedCaptioningEnabled)
    r.record("prefersCrossFadeTransitions", UIAccessibility.prefersCrossFadeTransitions)
    r.record("shouldDifferentiateWithoutColor", UIAccessibility.shouldDifferentiateWithoutColor)
    r.record("isGrayscaleEnabled", UIAccessibility.isGrayscaleEnabled)
    r.record("isGuidedAccessEnabled", UIAccessibility.isGuidedAccessEnabled)
    r.record("isDarkerSystemColorsEnabled", UIAccessibility.isDarkerSystemColorsEnabled)
    r.record("isInvertColorsEnabled", UIAccessibility.isInvertColorsEnabled)
    r.record("isMonoAudioEnabled", UIAccessibility.isMonoAudioEnabled)
    r.record("isOnOffSwitchLabelsEnabled", UIAccessibility.isOnOffSwitchLabelsEnabled)
    r.record("isReduceMotionEnabled", UIAccessibility.isReduceMotionEnabled)
    r.record("isReduceTransparencyEnabled", UIAccessibility.isReduceTransparencyEnabled)
    r.record("isShakeToUndoEnabled", UIAccessibility.isShakeToUndoEnabled)
    r.record("isSpeakScreenEnabled", UIAccessibility.isSpeakScreenEnabled)
    r.record("isSpeakSelectionEnabled", UIAccessibility.isSpeakSelectionEnabled)
    r.record("hearingDevicePairedEar", UIAccessibility.hearingDevicePairedEar.rawValue)
}
