// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_constants_transition(_ r: Recorder) {
    r.record("CATransitionType", [CATransitionType.fade.rawValue, CATransitionType.moveIn.rawValue, CATransitionType.push.rawValue, CATransitionType.reveal.rawValue])
    r.record("CATransitionType.rebuilt", [CATransitionType(rawValue: CATransitionType.fade.rawValue) == .fade, CATransitionType(rawValue: CATransitionType.moveIn.rawValue) == .moveIn, CATransitionType(rawValue: CATransitionType.push.rawValue) == .push, CATransitionType(rawValue: CATransitionType.reveal.rawValue) == .reveal])
    r.record("CATransitionSubtype", [CATransitionSubtype.fromRight.rawValue, CATransitionSubtype.fromLeft.rawValue, CATransitionSubtype.fromTop.rawValue, CATransitionSubtype.fromBottom.rawValue])
    r.record("CATransitionSubtype.rebuilt", [CATransitionSubtype(rawValue: CATransitionSubtype.fromRight.rawValue) == .fromRight, CATransitionSubtype(rawValue: CATransitionSubtype.fromLeft.rawValue) == .fromLeft, CATransitionSubtype(rawValue: CATransitionSubtype.fromTop.rawValue) == .fromTop, CATransitionSubtype(rawValue: CATransitionSubtype.fromBottom.rawValue) == .fromBottom])
}
