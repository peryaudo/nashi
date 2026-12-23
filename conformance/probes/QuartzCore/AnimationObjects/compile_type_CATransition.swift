// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CATransition(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol
        & Sendable & SendableMetatype>(_: T.Type) {}
    require(CATransition.self)
    let _: (CATransition) -> Void = { a in
        let _: CATransitionType = a.type
        a.type = .push
        let _: CATransitionSubtype? = a.subtype
        a.subtype = nil
        let _: Float = a.startProgress
        let _: Float = a.endProgress
        a.startProgress = 0
        a.endProgress = 1
    }
    r.record("compiled", true)
}
