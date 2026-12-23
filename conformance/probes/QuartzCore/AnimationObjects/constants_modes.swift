// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_constants_modes(_ r: Recorder) {
    r.record("CAMediaTimingFillMode", [CAMediaTimingFillMode.removed.rawValue, CAMediaTimingFillMode.forwards.rawValue, CAMediaTimingFillMode.backwards.rawValue, CAMediaTimingFillMode.both.rawValue])
    r.record("CAMediaTimingFillMode.rebuilt", [CAMediaTimingFillMode(rawValue: CAMediaTimingFillMode.removed.rawValue) == .removed, CAMediaTimingFillMode(rawValue: CAMediaTimingFillMode.forwards.rawValue) == .forwards, CAMediaTimingFillMode(rawValue: CAMediaTimingFillMode.backwards.rawValue) == .backwards, CAMediaTimingFillMode(rawValue: CAMediaTimingFillMode.both.rawValue) == .both])
    r.record("CAAnimationCalculationMode", [CAAnimationCalculationMode.linear.rawValue, CAAnimationCalculationMode.discrete.rawValue, CAAnimationCalculationMode.paced.rawValue, CAAnimationCalculationMode.cubic.rawValue, CAAnimationCalculationMode.cubicPaced.rawValue])
    r.record("CAAnimationCalculationMode.rebuilt", [CAAnimationCalculationMode(rawValue: CAAnimationCalculationMode.linear.rawValue) == .linear, CAAnimationCalculationMode(rawValue: CAAnimationCalculationMode.discrete.rawValue) == .discrete, CAAnimationCalculationMode(rawValue: CAAnimationCalculationMode.paced.rawValue) == .paced, CAAnimationCalculationMode(rawValue: CAAnimationCalculationMode.cubic.rawValue) == .cubic, CAAnimationCalculationMode(rawValue: CAAnimationCalculationMode.cubicPaced.rawValue) == .cubicPaced])
    r.record("CAAnimationRotationMode", [CAAnimationRotationMode.rotateAuto.rawValue, CAAnimationRotationMode.rotateAutoReverse.rawValue])
    r.record("CAAnimationRotationMode.rebuilt", [CAAnimationRotationMode(rawValue: CAAnimationRotationMode.rotateAuto.rawValue) == .rotateAuto, CAAnimationRotationMode(rawValue: CAAnimationRotationMode.rotateAutoReverse.rawValue) == .rotateAutoReverse])
}
