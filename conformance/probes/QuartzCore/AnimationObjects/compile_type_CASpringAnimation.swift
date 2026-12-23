// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CASpringAnimation(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol
        & Sendable & SendableMetatype>(_: T.Type) {}
    require(CASpringAnimation.self)
    let _: (CFTimeInterval, CGFloat) -> CASpringAnimation = {
        CASpringAnimation(perceptualDuration: $0, bounce: $1)
    }
    let _: (CASpringAnimation) -> Void = { a in
        a.mass = a.mass as CGFloat
        a.stiffness = a.stiffness as CGFloat
        a.damping = a.damping as CGFloat
        a.initialVelocity = a.initialVelocity as CGFloat
        a.allowsOverdamping = a.allowsOverdamping
        let _: CFTimeInterval = a.settlingDuration
        let _: CFTimeInterval = a.perceptualDuration
        let _: CGFloat = a.bounce
    }
    r.record("compiled", true)
}
