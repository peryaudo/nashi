// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAAnimationGroup(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol
        & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAAnimationGroup.self)
    let _: (CAAnimationGroup) -> Void = { a in
        let _: [CAAnimation]? = a.animations
        a.animations = nil
    }
    r.record("compiled", true)
}
