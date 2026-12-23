// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_poplar_stoat_spoken_words(_ r: Recorder) {
    r.record("fill", CAMediaTimingFillMode(rawValue: "forwards") == .forwards)
    r.record("pace", CAAnimationCalculationMode(rawValue: "cubic") == .cubic)
    r.record("turn", CAAnimationRotationMode(rawValue: "auto") == .rotateAuto)
    r.record("kind", CATransitionType(rawValue: "moveIn") == .moveIn)
    r.record("side", CATransitionSubtype(rawValue: "fromTop") == .fromTop)
    r.record("raw", [CAMediaTimingFillMode.both.rawValue, CAAnimationCalculationMode.paced.rawValue,
                     CATransitionSubtype.fromRight.rawValue, CAValueFunctionName.scaleZ.rawValue])
}
