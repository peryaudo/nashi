// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAAnimation(_ r: Recorder) {
    func require<T: CAAction & CAMediaTiming & NSCoding & NSCopying & NSSecureCoding & CVarArg
        & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable
        & NSObjectProtocol>(_: T.Type) {}
    require(CAAnimation.self)
    let _: (CAAnimation) -> Void = { a in
        let _: CAMediaTimingFunction? = a.timingFunction
        a.timingFunction = nil
        let _: (any CAAnimationDelegate)? = a.delegate
        a.delegate = nil
        a.isRemovedOnCompletion = a.isRemovedOnCompletion
        a.preferredFrameRateRange = a.preferredFrameRateRange
        a.beginTime = a.beginTime
        a.timeOffset = a.timeOffset
        a.repeatCount = a.repeatCount
        a.repeatDuration = a.repeatDuration
        a.duration = a.duration
        a.speed = a.speed
        a.autoreverses = a.autoreverses
        a.fillMode = a.fillMode
        let _: Bool = a.shouldArchiveValue(forKey: "duration")
        let _: (String, Any, [AnyHashable: Any]?) -> Void = {
            a.run(forKey: $0, object: $1, arguments: $2)
        }
        let _: (NSZone?) -> Any = { a.copy(with: $0) }
        let _: (NSCoder) -> Void = { a.encode(with: $0) }
    }
    let _: (String) -> Any? = { CAAnimation.defaultValue(forKey: $0) }
    let _: Bool = CAAnimation.supportsSecureCoding
    let _: (NSCoder) -> CAAnimation? = { CAAnimation(coder: $0) }
    r.record("compiled", true)
}
