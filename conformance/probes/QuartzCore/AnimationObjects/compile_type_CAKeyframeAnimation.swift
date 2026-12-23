// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAKeyframeAnimation(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol
        & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAKeyframeAnimation.self)
    let _: (CAKeyframeAnimation) -> Void = { a in
        let _: [Any]? = a.values
        a.values = nil
        let _: CGPath? = a.path
        a.path = nil
        let _: [NSNumber]? = a.keyTimes
        a.keyTimes = nil
        let _: [CAMediaTimingFunction]? = a.timingFunctions
        a.timingFunctions = nil
        let _: CAAnimationCalculationMode = a.calculationMode
        a.calculationMode = .paced
        let _: CAAnimationRotationMode? = a.rotationMode
        a.rotationMode = nil
        let _: [NSNumber]? = a.tensionValues
        a.tensionValues = nil
        let _: [NSNumber]? = a.continuityValues
        a.continuityValues = nil
        let _: [NSNumber]? = a.biasValues
        a.biasValues = nil
    }
    r.record("compiled", true)
}
