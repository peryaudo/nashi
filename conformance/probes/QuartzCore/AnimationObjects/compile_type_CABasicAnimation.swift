// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CABasicAnimation(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol
        & Sendable & SendableMetatype>(_: T.Type) {}
    require(CABasicAnimation.self)
    let _: (CABasicAnimation) -> Void = { a in
        let _: Any? = a.fromValue
        let _: Any? = a.toValue
        let _: Any? = a.byValue
        a.fromValue = nil
        a.toValue = 1
        a.byValue = "x"
    }
    r.record("compiled", true)
}
