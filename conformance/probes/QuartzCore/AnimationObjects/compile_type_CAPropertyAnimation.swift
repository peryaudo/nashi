// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAPropertyAnimation(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol
        & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAPropertyAnimation.self)
    let _: (String?) -> CAPropertyAnimation = { CAPropertyAnimation(keyPath: $0) }
    let _: (CAPropertyAnimation) -> Void = { a in
        let _: String? = a.keyPath
        a.keyPath = nil
        a.isAdditive = a.isAdditive
        a.isCumulative = a.isCumulative
        let _: CAValueFunction? = a.valueFunction
        a.valueFunction = nil
    }
    r.record("compiled", true)
}
