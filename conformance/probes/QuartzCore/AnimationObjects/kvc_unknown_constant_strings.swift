// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_kvc_unknown_constant_strings(_ r: Recorder) {
    let basic = CABasicAnimation()
    basic.setValue("sideways", forKey: "fillMode")
    r.record("fillMode", basic.fillMode.rawValue)
    let transition = CATransition()
    transition.setValue("swirl", forKey: "type")
    r.record("type", transition.type.rawValue)
    let keyframe = CAKeyframeAnimation()
    keyframe.setValue("wobbly", forKey: "calculationMode")
    r.record("calculationMode", keyframe.calculationMode.rawValue)
}
